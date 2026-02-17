require('dotenv').config();
const db = require('./db');

async function checkTable() {
    try {
        const [rows] = await db.query('SELECT * FROM habit_reduction_logs ORDER BY entry_datetime DESC LIMIT 20');
        console.log("Habit Reduction Logs (Last 20):");
        console.table(rows);
    } catch (err) {
        console.error("Error:", err.message);
    } finally {
        // Pool doesn't need explicit close usually for this script but let's exit
        process.exit();
    }
}

checkTable();
