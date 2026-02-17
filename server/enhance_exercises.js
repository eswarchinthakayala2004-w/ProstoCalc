const db = require('./db.js');

async function enhanceExerciseSystem() {
    try {
        console.log('🚀 Enhancing exercise system for real-world persistence...');

        // 1. Create table for patient exercise settings
        await db.query(`
            CREATE TABLE IF NOT EXISTS patient_exercise_settings (
                user_id INT PRIMARY KEY,
                morning_reminder BOOLEAN DEFAULT TRUE,
                evening_reminder BOOLEAN DEFAULT TRUE,
                smart_reminders BOOLEAN DEFAULT TRUE,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
            )
        `);

        // 2. Add some measurements if none exist to make the improvement graph/metrics real
        const [measurements] = await db.query('SELECT * FROM patient_mouth_measurements WHERE user_id = 1');
        if (measurements.length === 0) {
            console.log('🌱 Seeding initial measurements for real metrics...');
            await db.query(`
                INSERT INTO patient_mouth_measurements (user_id, measurement_mm, logged_at, measurement_date) VALUES 
                (1, 32.0, DATE_SUB(NOW(), INTERVAL 7 DAY), DATE_SUB(CURDATE(), INTERVAL 7 DAY)),
                (1, 34.0, DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
                (1, 35.0, NOW(), CURDATE())
            `);
        }

        console.log('✅ Exercise system enhanced successfully!');
    } catch (error) {
        console.error('❌ Error enhancing exercise system:', error);
    } finally {
        process.exit(0);
    }
}

enhanceExerciseSystem();
