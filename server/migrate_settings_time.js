const db = require('./db.js');

async function updateSettingsSchema() {
    try {
        console.log('🚀 Updating exercise settings schema for custom timings...');

        await db.query(`
            ALTER TABLE patient_exercise_settings 
            ADD COLUMN IF NOT EXISTS morning_time TIME DEFAULT '09:00:00',
            ADD COLUMN IF NOT EXISTS evening_time TIME DEFAULT '20:00:00'
        `);

        console.log('✅ Schema updated successfully!');
    } catch (error) {
        console.error('❌ Error updating schema:', error);
    } finally {
        process.exit(0);
    }
}

updateSettingsSchema();
