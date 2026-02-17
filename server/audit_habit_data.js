require('dotenv').config();
const db = require('./db');

async function auditData() {
    const patient_id = 7;
    console.log(`Auditing Habit Data for Patient ${patient_id}...`);

    try {
        // 1. Total Rows/Entries
        const [countRows] = await db.execute(
            'SELECT COUNT(*) as total_entries FROM habit_reduction_logs WHERE patient_id = ?',
            [patient_id]
        );
        const totalEntries = countRows[0].total_entries;

        // 2. Sum of Consumption
        const [sumRows] = await db.execute(
            'SELECT SUM(tobacco_count) as total_tobacco, SUM(areca_count) as total_areca FROM habit_reduction_logs WHERE patient_id = ?',
            [patient_id]
        );
        const t = parseInt(sumRows[0].total_tobacco || 0);
        const a = parseInt(sumRows[0].total_areca || 0);
        const grandTotal = t + a;

        // 3. Time of Day Distribution (Entry Count)
        const [hourlyLogs] = await db.execute(
            `SELECT HOUR(entry_datetime) as hour_val, COUNT(*) as count 
             FROM habit_reduction_logs 
             WHERE patient_id = ? 
             GROUP BY HOUR(entry_datetime)`,
            [patient_id]
        );

        console.log("\n--- REAL DATABASE CONTENT ---");
        console.log(`Total Log Entries (Rows): ${totalEntries}`);
        console.log(`Total Tobacco Consumed: ${t}`);
        console.log(`Total Areca Consumed: ${a}`);
        console.log(`Grand Total Consumption: ${grandTotal}`);
        console.log(`Calculated 7-Day Avg (Total / 7): ${(grandTotal / 7).toFixed(1)}`);

        console.log("\nTime of Day Distribution (Hour -> Count):");
        console.table(hourlyLogs);

    } catch (err) {
        console.error("Error:", err);
    } // Allow process to exit
    process.exit();
}

auditData();
