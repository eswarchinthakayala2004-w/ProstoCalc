
const db = require('./db');
async function run() {
    try {
        const [rows] = await db.execute("DESCRIBE ai_cost_estimation_items");
        console.log("ai_cost_estimation_items columns:", rows);
        const [rows2] = await db.execute("DESCRIBE ai_treatment_explanations");
        console.log("ai_treatment_explanations columns:", rows2);
    } catch (e) { console.error(e); }
    process.exit();
}
run();
