const express = require('express');
const router = express.Router();
const bcrypt = require('bcryptjs');
const db = require('../db');

// Login Patient
router.post('/login_patient', async (req, res) => {
    const { email, password } = req.body;
    if (!email || !password) {
        return res.json({ status: 'error', message: 'Incomplete credentials.' });
    }

    const normalizedEmail = email.toLowerCase().trim();

    try {
        const [rows] = await db.execute('SELECT id, full_name, password_hash FROM patients WHERE email = ?', [normalizedEmail]);
        if (rows.length > 0) {
            const user = rows[0];
            const isMatch = await bcrypt.compare(password, user.password_hash);
            if (isMatch) {
                res.json({
                    status: 'success',
                    message: 'Authentication successful.',
                    user: { id: user.id, full_name: user.full_name, email: normalizedEmail, role: 'patient' }
                });
            } else {
                res.json({ status: 'error', message: 'Incorrect password. Please try again.' });
            }
        } else {
            res.json({ status: 'error', message: 'No account found with this email.' });
        }
    } catch (err) {
        res.json({ status: 'error', message: `Database error: ${err.message}` });
    }
});

// Login Dentist
router.post('/login_dentist', async (req, res) => {
    const { email, password } = req.body;
    if (!email || !password) {
        return res.json({ status: 'error', message: 'Incomplete credentials.' });
    }

    const normalizedEmail = email.toLowerCase().trim();

    try {
        const [rows] = await db.execute('SELECT id, full_name, password_hash FROM dentists WHERE email = ?', [normalizedEmail]);
        if (rows.length > 0) {
            const user = rows[0];
            const isMatch = await bcrypt.compare(password, user.password_hash);
            if (isMatch) {
                res.json({
                    status: 'success',
                    message: 'Authentication successful.',
                    user: { id: user.id, full_name: user.full_name, email: normalizedEmail, role: 'dentist' }
                });
            } else {
                res.json({ status: 'error', message: 'Incorrect password. Please try again.' });
            }
        } else {
            res.json({ status: 'error', message: 'No account found with this email.' });
        }
    } catch (err) {
        res.json({ status: 'error', message: `Database error: ${err.message}` });
    }
});

// Signup Patient
router.post('/signup_patient', async (req, res) => {
    const { full_name, email, password } = req.body;
    if (!full_name || !email || !password) {
        return res.json({ status: 'error', message: 'Incomplete data.' });
    }

    const normalizedEmail = email.toLowerCase().trim();
    const passwordHash = await bcrypt.hash(password, 10);

    try {
        const [checks] = await db.execute('SELECT id FROM patients WHERE email = ?', [normalizedEmail]);
        if (checks.length > 0) {
            return res.json({ status: 'error', message: 'This email address is already associated with an account. Please sign in.' });
        }

        await db.execute('INSERT INTO patients (full_name, email, password_hash) VALUES (?, ?, ?)', [full_name, normalizedEmail, passwordHash]);
        res.json({ status: 'success', message: 'Profile created successfully. You may now log in.' });
    } catch (err) {
        res.json({ status: 'error', message: `Database error: ${err.message}` });
    }
});

// Signup Dentist
router.post('/signup_dentist', async (req, res) => {
    const { full_name, email, password } = req.body;
    if (!full_name || !email || !password) {
        return res.json({ status: 'error', message: 'Incomplete data.' });
    }

    const normalizedEmail = email.toLowerCase().trim();
    const passwordHash = await bcrypt.hash(password, 10);

    try {
        const [checks] = await db.execute('SELECT id FROM dentists WHERE email = ?', [normalizedEmail]);
        if (checks.length > 0) {
            return res.json({ status: 'error', message: 'This email address is already associated with an account. Please sign in.' });
        }

        await db.execute('INSERT INTO dentists (full_name, email, password_hash) VALUES (?, ?, ?)', [full_name, normalizedEmail, passwordHash]);
        res.json({ status: 'success', message: 'Profile created successfully. You may now log in.' });
    } catch (err) {
        res.json({ status: 'error', message: `Database error: ${err.message}` });
    }
});

// Forgot Password
router.post('/forgot_password', async (req, res) => {
    const { email, role } = req.body;
    if (!email || !role) return res.json({ status: 'error', message: 'Email and role are required.' });

    const normalizedEmail = email.toLowerCase().trim();
    const table = role === 'dentist' ? 'dentists' : 'patients';

    try {
        const [users] = await db.execute(`SELECT id FROM ${table} WHERE email = ?`, [normalizedEmail]);
        if (users.length === 0) return res.json({ status: 'error', message: 'No account found with this email.' });

        const otp = Math.floor(100000 + Math.random() * 900000).toString();
        const expires_at = Date.now() + 10 * 60 * 1000; // 10 minutes from now

        await db.execute('DELETE FROM password_resets WHERE email = ? AND role = ?', [normalizedEmail, role]);
        await db.execute('INSERT INTO password_resets (email, otp, role, expires_at) VALUES (?, ?, ?, ?)', [normalizedEmail, otp, role, expires_at]);

        res.json({ status: 'success', message: 'OTP sent successfully.', otp });
    } catch (err) {
        res.json({ status: 'error', message: err.message });
    }
});

// Verify OTP
router.post('/verify_otp', async (req, res) => {
    const { email, role, otp } = req.body;
    if (!email || !role || !otp) return res.json({ status: 'error', message: 'Email, role, and OTP are required.' });

    const normalizedEmail = email.toLowerCase().trim();

    try {
        const [rows] = await db.execute('SELECT * FROM password_resets WHERE email = ? AND role = ? AND otp = ?', [normalizedEmail, role, otp]);
        if (rows.length > 0) {
            const expiresAt = Number(rows[0].expires_at);
            if (expiresAt > Date.now()) {
                res.json({ status: 'success', message: 'OTP verified successfully.' });
            } else {
                res.json({ status: 'error', message: 'OTP has expired.' });
            }
        } else {
            res.json({ status: 'error', message: 'Invalid OTP.' });
        }
    } catch (err) {
        res.json({ status: 'error', message: err.message });
    }
});

// Reset Password
router.post('/reset_password', async (req, res) => {
    const { email, role, password, new_password, otp } = req.body;
    const finalPassword = password || new_password;

    if (!email || !role || !finalPassword || !otp) {
        return res.json({ status: 'error', message: 'Missing data.' });
    }

    const normalizedEmail = email.toLowerCase().trim();
    const table = role === 'dentist' ? 'dentists' : 'patients';

    try {
        // Verify OTP one last time before resetting
        const [rows] = await db.execute('SELECT * FROM password_resets WHERE email = ? AND role = ? AND otp = ?', [normalizedEmail, role, otp]);
        if (rows.length === 0) {
            return res.json({ status: 'error', message: 'Invalid or unauthorized reset attempt.' });
        }

        const expiresAt = Number(rows[0].expires_at);
        if (expiresAt <= Date.now()) {
            return res.json({ status: 'error', message: 'Your security token has expired. Please request a new OTP.' });
        }

        const passwordHash = await bcrypt.hash(finalPassword, 10);
        await db.execute(`UPDATE ${table} SET password_hash = ? WHERE email = ?`, [passwordHash, normalizedEmail]);
        await db.execute('DELETE FROM password_resets WHERE email = ? AND role = ?', [normalizedEmail, role]);

        res.json({ status: 'success', message: 'Password has been reset successfully.' });
    } catch (err) {
        res.json({ status: 'error', message: err.message });
    }
});

// Save Patient Location
router.post('/save_patient_location', async (req, res) => {
    const { patient_id, latitude, longitude, street_address, city, district, state, postal_code, country } = req.body;
    if (!patient_id || latitude === undefined || longitude === undefined) {
        return res.json({ status: 'error', message: 'Incomplete location data.' });
    }

    try {
        const [existing] = await db.execute('SELECT id FROM patient_locations WHERE patient_id = ?', [patient_id]);
        if (existing.length > 0) {
            await db.execute(`
                UPDATE patient_locations SET 
                latitude = ?, longitude = ?, street_address = ?, city = ?, district = ?, state = ?, postal_code = ?, country = ?
                WHERE patient_id = ?
            `, [latitude, longitude, street_address || null, city || null, district || null, state || null, postal_code || null, country || null, patient_id]);
        } else {
            await db.execute(`
                INSERT INTO patient_locations 
                (patient_id, latitude, longitude, street_address, city, district, state, postal_code, country) 
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            `, [patient_id, latitude, longitude, street_address || null, city || null, district || null, state || null, postal_code || null, country || null]);
        }
        await db.execute('UPDATE patients SET latitude = ?, longitude = ? WHERE id = ?', [latitude, longitude, patient_id]);
        res.json({ status: 'success', message: 'Location details saved successfully.' });
    } catch (err) {
        res.json({ status: 'error', message: `Database error: ${err.message}` });
    }
});

// Get Patient Details
router.get('/get_patient_details', async (req, res) => {
    const { patient_id } = req.query;
    if (!patient_id) return res.json({ status: 'error', message: 'Missing patient ID.' });

    try {
        const query = `
            SELECT p.id, p.full_name, p.email, 
                   l.latitude, l.longitude, l.street_address, 
                   l.city, l.district, l.state, l.postal_code, l.country,
                   d.full_name as doctor_name, d.clinic_name, d.license_number, d.email as doctor_email,
                   pp.age, pp.gender, pp.medical_history
            FROM patients p 
            LEFT JOIN patient_locations l ON p.id = l.patient_id 
            LEFT JOIN dentists d ON p.dentist_id = d.id
            LEFT JOIN patient_profiles pp ON p.id = pp.patient_id
            WHERE p.id = ?
        `;
        const [rows] = await db.execute(query, [patient_id]);
        if (rows.length > 0) {
            res.json({ status: 'success', data: rows[0] });
        } else {
            res.json({ status: 'error', message: 'Patient not found.' });
        }
    } catch (err) {
        res.json({ status: 'error', message: err.message });
    }
});

// Save Patient Profile
router.post('/save_patient_profile', async (req, res) => {
    const { patient_id, age, gender, medical_history } = req.body;
    if (!patient_id) return res.json({ status: 'error', message: 'Missing patient ID.' });

    try {
        const [existing] = await db.execute('SELECT patient_id FROM patient_profiles WHERE patient_id = ?', [patient_id]);
        if (existing.length > 0) {
            await db.execute('UPDATE patient_profiles SET age = ?, gender = ?, medical_history = ? WHERE patient_id = ?', [age || 0, gender || '', medical_history || '', patient_id]);
        } else {
            await db.execute('INSERT INTO patient_profiles (patient_id, age, gender, medical_history) VALUES (?, ?, ?, ?)', [patient_id, age || 0, gender || '', medical_history || '']);
        }
        res.json({ status: 'success', message: 'Profile updated successfully.' });
    } catch (err) {
        res.json({ status: 'error', message: err.message });
    }
});

// Save Patient Full Profile (Clinical + Location)
router.post('/save_patient_full_profile', async (req, res) => {
    const { patient_id, age, gender, medical_history, latitude, longitude, street_address, city, state, postal_code, country } = req.body;
    if (!patient_id) return res.json({ status: 'error', message: 'Missing patient ID.' });

    const conn = await db.getConnection();
    try {
        await conn.beginTransaction();

        // 1. Profile
        const [existingProf] = await conn.execute('SELECT patient_id FROM patient_profiles WHERE patient_id = ?', [patient_id]);
        if (existingProf.length > 0) {
            await conn.execute('UPDATE patient_profiles SET age = ?, gender = ?, medical_history = ? WHERE patient_id = ?', [age || 0, gender || '', medical_history || '', patient_id]);
        } else {
            await conn.execute('INSERT INTO patient_profiles (patient_id, age, gender, medical_history) VALUES (?, ?, ?, ?)', [patient_id, age || 0, gender || '', medical_history || '']);
        }

        // 2. Location
        if (latitude !== undefined && longitude !== undefined) {
            const [existingLoc] = await conn.execute('SELECT id FROM patient_locations WHERE patient_id = ?', [patient_id]);
            if (existingLoc.length > 0) {
                await conn.execute(`
                    UPDATE patient_locations SET 
                    latitude = ?, longitude = ?, street_address = ?, city = ?, state = ?, postal_code = ?, country = ?
                    WHERE patient_id = ?
                `, [latitude, longitude, street_address || null, city || null, state || null, postal_code || null, country || null, patient_id]);
            } else {
                await conn.execute(`
                    INSERT INTO patient_locations 
                    (patient_id, latitude, longitude, street_address, city, state, postal_code, country) 
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                `, [patient_id, latitude, longitude, street_address || null, city || null, state || null, postal_code || null, country || null]);
            }
            await conn.execute('UPDATE patients SET latitude = ?, longitude = ? WHERE id = ?', [latitude, longitude, patient_id]);
        }

        await conn.commit();
        res.json({ status: 'success', message: 'Full clinical profile synchronized.' });
    } catch (err) {
        await conn.rollback();
        res.json({ status: 'error', message: `Security protocol failed: ${err.message}` });
    } finally {
        conn.release();
    }
});

// List Patients
router.get('/list_patients', async (req, res) => {
    try {
        const [rows] = await db.execute('SELECT id, full_name, email FROM patients');
        res.json(rows);
    } catch (err) {
        res.json({ status: 'error', message: err.message });
    }
});

// Update Patient Location (simple)
router.post('/update_patient_location', async (req, res) => {
    const { patient_id, latitude, longitude } = req.body;
    if (!patient_id || latitude === undefined || longitude === undefined) {
        return res.json({ status: 'error', message: 'Incomplete data.' });
    }
    try {
        await db.execute('UPDATE patients SET latitude = ?, longitude = ? WHERE id = ?', [latitude, longitude, patient_id]);
        res.json({ status: 'success', message: 'Location updated successfully.' });
    } catch (err) {
        res.json({ status: 'error', message: err.message });
    }
});

module.exports = router;
