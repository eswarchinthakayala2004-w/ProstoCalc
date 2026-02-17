
const db = require('./db');

async function checkTables() {
    try {
        console.log("--- Latest Estimation ---");
        const [estimations] = await db.execute('SELECT * FROM ai_cost_estimations ORDER BY id DESC LIMIT 1');
        console.log(estimations);

        if (estimations.length > 0) {
            const id = estimations[0].id;
            console.log(`--- Items for Estimation ${id} ---`);
            const [items] = await db.execute('SELECT * FROM ai_cost_estimation_items WHERE ai_cost_estimation_id = ?', [id]);
            console.log(items);

            console.log(`--- Explanation for Estimation ${id} ---`);
            const [explanations] = await db.execute('SELECT * FROM ai_treatment_explanations WHERE ai_cost_estimation_id = ?', [id]);
            console.log(explanations);
        }

    } catch (err) {
        console.error(err);
    } finally {
        process.exit();
    }
}

checkTables();
