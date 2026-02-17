require('dotenv').config();
const db = require('./db');

async function checkAnalytics() {
    const patient_id = 7;
    const days = 7;

    try {
        const limitDate = new Date();
        limitDate.setDate(limitDate.getDate() - days);
        const limitStr = limitDate.toISOString().split('T')[0];

        // Group by Day for Charts
        const [dailyLogs] = await db.execute(
            `SELECT DATE_FORMAT(entry_datetime, '%Y-%m-%d') as log_date, SUM(tobacco_count) as tobacco, SUM(areca_count) as areca, AVG(craving_level) as avg_craving
             FROM habit_reduction_logs 
             WHERE patient_id = ? AND entry_datetime >= ?
             GROUP BY log_date
             ORDER BY log_date ASC`,
            [patient_id, limitStr]
        );

        console.log("Analytics Query Result:");
        console.table(dailyLogs);
    } catch (err) {
        console.error("Error:", err.message);
    } finally {
        process.exit();
    }
}

checkAnalytics();
