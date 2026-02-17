const db = require('./db');

(async () => {
    try {
        console.log("Starting DB Migration for Habit Tracking...");

        // 1. Rename old table to backup if it exists
        try {
            await db.execute('RENAME TABLE habit_reduction_logs TO habit_reduction_logs_backup');
            console.log("Backed up old habit_reduction_logs.");
        } catch (e) {
            // Ignore if table doesn't exist or already renamed
            console.log("No old table to backup or already backed up.");
        }

        // 2. Create New Habit Logs Table
        const createLogsTable = `
            CREATE TABLE IF NOT EXISTS habit_reduction_logs (
                id INT AUTO_INCREMENT PRIMARY KEY, -- Changed to INT for compatibility if BIGINT issues arise, but BIGINT is fine usually.
                patient_id INT NOT NULL,
                entry_datetime DATETIME NOT NULL,
                tobacco_count INT DEFAULT 0,
                areca_count INT DEFAULT 0,
                craving_level INT NULL, -- 1-10
                mood_score INT NULL,    -- 1-5
                trigger_type VARCHAR(100) NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                INDEX idx_patient_date (patient_id, entry_datetime)
            )
        `;
        await db.execute(createLogsTable);
        console.log("Created Enhanced habit_reduction_logs table.");

        // 3. Create Baseline Table
        const createBaselineTable = `
            CREATE TABLE IF NOT EXISTS behavior_baseline (
                id INT AUTO_INCREMENT PRIMARY KEY,
                patient_id INT NOT NULL,
                tobacco_baseline INT DEFAULT 0,
                areca_baseline INT DEFAULT 0,
                baseline_recorded_date DATE,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                UNIQUE KEY unique_baseline (patient_id)
            )
        `;
        await db.execute(createBaselineTable);
        console.log("Created behavior_baseline table.");

        // 4. Seed some mock data for development (Optional but helpful for immediate testing)
        // Let's rely on the app to generate data or user to input.

    } catch (err) {
        console.error("Migration Error:", err);
    } finally {
        process.exit();
    }
})();
