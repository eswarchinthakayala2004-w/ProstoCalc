const express = require('express');
const router = express.Router();
const db = require('../db');
const axios = require('axios');

// Get Treatment Catalog
router.get('/get_treatment_catalog', async (req, res) => {
    const { dentist_id } = req.query;
    if (!dentist_id) {
        return res.json({ status: 'error', message: 'Missing dentist ID.' });
    }

    try {
        const sql = `
            SELECT c.*, 
            d.custom_cost, 
            COALESCE(d.is_enabled, 1) as is_enabled,
            COALESCE(d.custom_cost, c.default_cost) as effective_cost
            FROM treatment_catalog c
            LEFT JOIN dentist_treatment_costs d ON c.id = d.treatment_id AND d.dentist_id = ?
            ORDER BY c.category, c.name
        `;
        const [rows] = await db.execute(sql, [dentist_id]);
        // Convert rows to match expected types if necessary
        const data = rows.map(r => ({
            ...r,
            effective_cost: parseFloat(r.effective_cost),
            custom_cost: r.custom_cost ? parseFloat(r.custom_cost) : null,
            default_cost: parseFloat(r.default_cost),
            is_enabled: parseInt(r.is_enabled)
        }));
        res.json({ status: 'success', data });
    } catch (err) {
        res.json({ status: 'error', message: err.message });
    }
});

// Calculate AI Cost
router.post('/calculate_ai_cost', async (req, res) => {
    const { treatment_type, dentist_id, complexity = 'Medium', material = 'Standard', teeth_count = 1 } = req.body;
    if (!treatment_type || !dentist_id) {
        return res.json({ status: 'error', message: 'Incomplete parameters for AI analysis.' });
    }

    try {
        const sql = `
            SELECT COALESCE(d.custom_cost, c.default_cost) as effective_cost 
            FROM treatment_catalog c 
            LEFT JOIN dentist_treatment_costs d ON c.id = d.treatment_id AND d.dentist_id = ? 
            WHERE c.name = ?
        `;
        const [rows] = await db.execute(sql, [dentist_id, treatment_type]);
        const unit_price = rows.length > 0 ? parseFloat(rows[0].effective_cost) : 1000.0;

        let multiplier = 1.0;
        if (complexity === 'Low') multiplier *= 0.9;
        else if (complexity === 'High') multiplier *= 1.25;

        if (material === 'Premium') multiplier *= 1.15;
        else if (material === 'Biocompatible') multiplier *= 1.3;

        const volume_discount = teeth_count > 1 ? 0.95 : 1.0;
        const raw_total = unit_price * teeth_count * multiplier * volume_discount;
        const gst = raw_total * 0.05;
        const final_total = raw_total + gst;

        const justifications = [
            `The proposed ${treatment_type} procedure for ${teeth_count} unit(s) is clinically indicated based on the ${complexity} level reported. The use of ${material} grade material ensures optimal long-term success.`,
            `Critical Note: For ${teeth_count} teeth involving ${treatment_type}, our AI model suggests a focused follow-up after 48 hours to monitor tissue adaptation.`,
            `Clinical Justification: The ${complexity} complexity necessitates a multi-session approach. ${material} materials were selected to prevent secondary inflammation.`
        ];
        const recommendations = [
            "Post-op imaging recommended at 4 weeks.",
            "Recommend sensitive-care oral hygiene kit.",
            "Advised soft food diet for initial 72 hours."
        ];

        const explanation = justifications[Math.floor(Math.random() * justifications.length)];
        const rec = recommendations[Math.floor(Math.random() * recommendations.length)];

        res.json({
            status: "success",
            data: {
                base_cost: parseFloat(raw_total.toFixed(2)),
                gst: parseFloat(gst.toFixed(2)),
                total_cost: parseFloat(final_total.toFixed(2)),
                clinical_justification: explanation,
                recommendation: rec,
                engine_version: "ProstoAI-v2.1"
            }
        });
    } catch (err) {
        res.json({ status: 'error', message: err.message });
    }
});

// Update Treatment Costs
router.post('/update_treatment_costs', async (req, res) => {
    const { dentist_id, treatments } = req.body;
    if (!dentist_id || !treatments) {
        return res.json({ status: 'error', message: 'Missing data.' });
    }

    try {
        for (const t of treatments) {
            const { treatment_id, custom_cost, is_enabled } = t;
            // Check if exists
            const [existing] = await db.execute('SELECT id FROM dentist_treatment_costs WHERE dentist_id = ? AND treatment_id = ?', [dentist_id, treatment_id]);
            if (existing.length > 0) {
                await db.execute('UPDATE dentist_treatment_costs SET custom_cost = ?, is_enabled = ? WHERE dentist_id = ? AND treatment_id = ?', [custom_cost, is_enabled, dentist_id, treatment_id]);
            } else {
                await db.execute('INSERT INTO dentist_treatment_costs (dentist_id, treatment_id, custom_cost, is_enabled) VALUES (?, ?, ?, ?)', [dentist_id, treatment_id, custom_cost, is_enabled]);
            }
        }
        res.json({ status: 'success', message: 'Costs updated successfully.' });
    } catch (err) {
        res.json({ status: 'error', message: err.message });
    }
});

// Save Cost Estimation
// Save Cost Estimation (Atomic Transaction)
router.post('/save_cost_estimation', async (req, res) => {
    const { user_id, patient_id, dentist_id, treatment_plan_id, mode, total_cost, confidence, items, explanation, language, context } = req.body;

    console.log(`[save_cost_estimation] Starting atomic save. Items: ${items ? items.length : 0}, Expl: ${explanation ? 'Yes' : 'No'}`);

    const conn = await db.getConnection();
    try {
        await conn.beginTransaction();

        // 1. Insert Estimation
        const [estResult] = await conn.execute(
            'INSERT INTO ai_cost_estimations (user_id, patient_id, dentist_id, treatment_plan_id, mode, total_estimated_cost, confidence_score) VALUES (?, ?, ?, ?, ?, ?, ?)',
            [user_id || null, patient_id || null, dentist_id || null, treatment_plan_id || null, mode || 'quick', total_cost, confidence || 1.0]
        );
        const estimationId = estResult.insertId;

        // 2. Insert Items
        if (items && items.length > 0) {
            for (const i of items) {
                // Frontend sends: cost (unit), quantity, subtotal, source
                const unitCost = i.cost || 0;
                const quantity = i.quantity || 1;
                const subtotal = i.subtotal || unitCost;
                const source = i.source || 'default';

                await conn.execute(
                    'INSERT INTO ai_cost_estimation_items (ai_cost_estimation_id, treatment_name, unit_cost, quantity, subtotal, cost_source) VALUES (?, ?, ?, ?, ?, ?)',
                    [estimationId, i.name, unitCost, quantity, subtotal, source]
                );
            }
        }

        // 3. Insert Explanation (if present)
        if (explanation && explanation.trim() !== '') {
            await conn.execute(
                'INSERT INTO ai_treatment_explanations (ai_cost_estimation_id, context, explanation_text, language, disclaimer_version) VALUES (?, ?, ?, ?, ?)',
                [estimationId, context || 'calculator', explanation, language || 'en', 'v1.0']
            );
        }

        await conn.commit();
        console.log(`[save_cost_estimation] Success. ID: ${estimationId}`);
        res.json({ status: 'success', data: { estimation_id: estimationId } });
    } catch (err) {
        await conn.rollback();
        console.error("[save_cost_estimation] Transaction Failed:", err.message);
        res.json({ status: 'error', message: err.message });
    } finally {
        conn.release();
    }
});

// Get AI Cost Logs
router.get('/get_ai_cost_logs', async (req, res) => {
    const { dentist_id } = req.query;
    if (!dentist_id) return res.json({ status: 'error', message: 'Missing dentist ID' });

    try {
        const sql = `
            SELECT e.*, p.full_name as patient_name 
            FROM ai_cost_estimations e 
            LEFT JOIN patients p ON e.patient_id = p.id 
            WHERE e.dentist_id = ? 
            ORDER BY e.id DESC 
            LIMIT 50
        `;
        const [estimations] = await db.execute(sql, [dentist_id]);

        for (let est of estimations) {
            const [item_rows] = await db.execute('SELECT treatment_name, subtotal FROM ai_cost_estimation_items WHERE ai_cost_estimation_id = ?', [est.id]);
            est.items = item_rows;

            const [expl_rows] = await db.execute('SELECT explanation_text FROM ai_treatment_explanations WHERE ai_cost_estimation_id = ? ORDER BY created_at DESC LIMIT 1', [est.id]);
            est.explanations = expl_rows;
        }

        res.json({ status: 'success', data: estimations });
    } catch (err) {
        res.json({ status: 'error', message: err.message });
    }
});

// Save AI Explanation
router.post('/save_ai_explanation', async (req, res) => {
    const { estimation_id, text } = req.body;
    console.log(`[save_ai_explanation] Saving for EstID: ${estimation_id}, Text Length: ${text ? text.length : 0}`);
    try {
        await db.execute('INSERT INTO ai_treatment_explanations (ai_cost_estimation_id, explanation_text) VALUES (?, ?)', [estimation_id, text]);
        res.json({ status: 'success', message: 'Explanation saved.' });
    } catch (err) {
        console.error("Save AI Explanation Error:", err.message);
        res.json({ status: 'error', message: err.message });
    }
});

// Create Treatment Plan
router.post('/create_treatment_plan', async (req, res) => {
    const { dentist_id, patient_id, request_id, items, share_cost_details, share_ai_explanation, status = 'DRAFT', ai_explanation: input_ai_explanation, clinical_notes } = req.body;
    if (!dentist_id || !items) {
        return res.json({ status: 'error', message: 'Missing core data.' });
    }

    const conn = await db.getConnection();
    try {
        await conn.beginTransaction();

        const total_cost = items.reduce((sum, i) => sum + parseFloat(i.cost), 0);
        const ai_explanation = input_ai_explanation || `Based on the selected procedures (${items.length} items), the estimated cost of ₹${total_cost.toLocaleString()} covers local anesthesia, clinical preparation, and follow-up support.`;

        const [plan_result] = await conn.execute(`
            INSERT INTO treatment_plans (dentist_id, patient_id, request_id, total_cost, ai_explanation, clinical_notes, share_cost_details, share_ai_explanation, status) 
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        `, [dentist_id, patient_id || null, request_id || null, total_cost, ai_explanation, clinical_notes, share_cost_details ? 1 : 0, share_ai_explanation ? 1 : 0, status]);

        const plan_id = plan_result.insertId;

        for (const item of items) {
            const t_id = (item.treatment_id && item.treatment_id !== 0) ? item.treatment_id : null;
            await conn.execute(`
                INSERT INTO treatment_plan_items (plan_id, treatment_id, treatment_name, tooth_number, cost_override, sessions_estimate) 
                VALUES (?, ?, ?, ?, ?, ?)
            `, [plan_id, t_id, item.name || null, item.tooth_number || null, item.cost, item.sessions || 1]);
        }

        await conn.commit();
        res.json({ status: 'success', data: { plan_id, total_cost, ai_explanation } });
    } catch (err) {
        await conn.rollback();
        res.json({ status: 'error', message: err.message });
    } finally {
        conn.release();
    }
});

// Get Treatment Plan
router.get('/get_treatment_plan', async (req, res) => {
    const { plan_id, request_id } = req.query;
    try {
        let sql = "";
        let params = [];
        if (plan_id) {
            sql = `
                SELECT p.*, a.scheduled_date, a.scheduled_time, a.visit_status, a.rescheduled_from, a.actual_end_time 
                FROM treatment_plans p 
                LEFT JOIN appointments a ON p.request_id = a.request_id 
                WHERE p.id = ?
            `;
            params = [plan_id];
        } else if (request_id) {
            // Updated to ensure we get the TOTAL_COST and latest plan
            sql = `
                SELECT a.scheduled_date, a.scheduled_time, a.visit_status, a.rescheduled_from, a.actual_end_time, 
                       p.id as plan_id, p.id, p.clinical_notes, p.created_at, p.status, p.ai_explanation, 
                       p.share_cost_details, p.share_ai_explanation, p.total_cost
                FROM appointments a
                LEFT JOIN (
                    SELECT * FROM treatment_plans 
                    WHERE request_id = ? 
                    ORDER BY id DESC LIMIT 1
                ) p ON a.request_id = p.request_id
                WHERE a.request_id = ? 
                ORDER BY a.id DESC LIMIT 1
            `;
            params = [request_id, request_id];
        } else {
            return res.json({ status: 'error', message: 'Missing ID parameters.' });
        }

        const [rows] = await db.execute(sql, params);
        const plan = rows[0];

        if (plan) {
            if (plan.rescheduled_from) {
                const [orig_rows] = await db.execute(`
                    SELECT a.scheduled_date, h.reason 
                    FROM appointments a
                    LEFT JOIN appointment_status_history h ON a.id = h.appointment_id 
                    WHERE a.id = ? AND h.new_status = 'postponed'
                    LIMIT 1
                `, [plan.rescheduled_from]);
                if (orig_rows.length > 0) {
                    plan.original_date = orig_rows[0].scheduled_date;
                    plan.postpone_reason = orig_rows[0].reason;
                }
            }

            const actualPlanId = plan.plan_id || plan.id;
            const [item_rows] = await db.execute(`
                SELECT i.*, COALESCE(i.treatment_name, t.name, 'AI Estimated Treatment') as name, 
                i.cost_override as cost, t.category 
                FROM treatment_plan_items i 
                LEFT JOIN treatment_catalog t ON i.treatment_id = t.id 
                WHERE i.plan_id = ?
            `, [actualPlanId]);

            // Ensure numbers are parsed correctly and keys are aligned for all frontend views
            plan.total_cost = parseFloat(plan.total_cost || 0);
            plan.items = item_rows.map(item => ({
                ...item,
                cost: parseFloat(item.cost_override || 0),
                cost_override: parseFloat(item.cost_override || 0),
                treatment_name: item.name, // SecureChatView expects this
                name: item.name // PatientTreatmentPlanView expects this
            }));

            res.json({ status: 'success', data: plan });
        } else {
            res.json({ status: 'success', data: null });
        }
    } catch (err) {
        res.json({ status: 'error', message: err.message });
    }
});

// Update Timeline
router.post('/update_timeline', async (req, res) => {
    const { request_id, status, notes } = req.body;
    if (!request_id || !status) return res.json({ status: 'error', message: 'Missing request_id or status.' });

    const conn = await db.getConnection();
    try {
        await conn.beginTransaction();
        await conn.execute('INSERT INTO treatment_timeline (request_id, status, notes) VALUES (?, ?, ?)', [request_id, status, notes || null]);
        if (status === 'COMPLETED') {
            await conn.execute('UPDATE consultation_requests SET status = "COMPLETED" WHERE id = ?', [request_id]);
        }
        await conn.commit();
        res.json({ status: 'success', message: `Timeline updated to ${status}.` });
    } catch (err) {
        await conn.rollback();
        res.json({ status: 'error', message: err.message });
    } finally {
        conn.release();
    }
});

// Get Timeline
router.get('/get_timeline', async (req, res) => {
    const { request_id } = req.query;
    if (!request_id) return res.json({ status: 'error', message: 'Missing request_id' });

    try {
        const [rows] = await db.execute('SELECT * FROM treatment_timeline WHERE request_id = ? ORDER BY id ASC', [request_id]);
        res.json({ status: 'success', data: rows });
    } catch (err) {
        res.json({ status: 'error', message: err.message });
    }
});

// Update Plan Notes
router.post('/update_plan_notes', async (req, res) => {
    const { request_id, notes } = req.body;
    if (!request_id) return res.json({ status: 'error', message: 'Missing request_id' });

    try {
        await db.execute('UPDATE treatment_plans SET clinical_notes = ? WHERE request_id = ?', [notes, request_id]);
        res.json({ status: 'success', message: 'Notes updated' });
    } catch (err) {
        res.json({ status: 'error', message: err.message });
    }
});

// Explain Cost AI
router.post('/explain_cost_ai', async (req, res) => {
    const { userPrompt } = req.body;
    if (!userPrompt) return res.json({ status: 'error', message: 'userPrompt required' });

    try {
        const response = await axios.post("https://prosto-calc.vercel.app/api/explain-cost", { userPrompt });
        if (response.data && response.data.result) {
            res.json({ status: 'success', data: { explanation: response.data.result } });
        } else {
            res.json({ status: 'success', data: response.data });
        }
    } catch (err) {
        res.json({ status: 'error', message: err.message });
    }
});

module.exports = router;
