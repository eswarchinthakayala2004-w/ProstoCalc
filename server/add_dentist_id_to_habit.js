const db = require('./db');

async function addDentistIdColumn() {
    try {
        // Add dentist_id column if it doesn't exist
        await db.execute(`
            ALTER TABLE habit_risk_analysis 
            ADD COLUMN IF NOT EXISTS dentist_id INT DEFAULT NULL
        `);
        console.log('✅ dentist_id column added to habit_risk_analysis table.');
        process.exit(0);
    } catch (err) {
        // Column might already exist
        if (err.message.includes('Duplicate column')) {
            console.log('✅ dentist_id column already exists.');
            process.exit(0);
        }
        console.error('❌ Error:', err.message);
        process.exit(1);
    }
}

addDentistIdColumn();
