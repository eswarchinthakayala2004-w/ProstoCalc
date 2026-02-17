require('dotenv').config();
const db = require('./db');

async function migrateStreaks() {
    console.log("=== Streak System Migration ===\n");

    try {
        // 1. Create daily_streak_logs table (source of truth)
        console.log("1. Creating daily_streak_logs table...");
        await db.execute(`
            CREATE TABLE IF NOT EXISTS daily_streak_logs (
                id BIGINT PRIMARY KEY AUTO_INCREMENT,
                patient_id BIGINT NOT NULL,
                streak_type VARCHAR(50) NOT NULL,
                log_date DATE NOT NULL,
                is_completed BOOLEAN NOT NULL DEFAULT TRUE,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                UNIQUE KEY unique_patient_log (patient_id, streak_type, log_date),
                INDEX idx_patient_type_date (patient_id, streak_type, log_date)
            )
        `);
        console.log("   ✅ daily_streak_logs created.\n");

        // 2. Alter health_streaks to add new columns (if not already present)
        console.log("2. Altering health_streaks table...");
        const columnsToAdd = [
            { name: 'streak_status', sql: "ADD COLUMN streak_status ENUM('active','broken') DEFAULT 'active'" },
            { name: 'last_break_date', sql: "ADD COLUMN last_break_date DATE NULL" },
            { name: 'consistency_score', sql: "ADD COLUMN consistency_score INT DEFAULT 0" },
            { name: 'relapse_risk_score', sql: "ADD COLUMN relapse_risk_score INT DEFAULT 0" },
            { name: 'longest_streak', sql: "ADD COLUMN longest_streak INT DEFAULT 0" },
            { name: 'updated_at', sql: "ADD COLUMN updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP" }
        ];

        const [cols] = await db.execute(`SHOW COLUMNS FROM health_streaks`);
        const existingCols = cols.map(c => c.Field);

        for (const col of columnsToAdd) {
            if (!existingCols.includes(col.name)) {
                try {
                    await db.execute(`ALTER TABLE health_streaks ${col.sql}`);
                    console.log(`   ✅ Added column: ${col.name}`);
                } catch (e) {
                    if (e.code === 'ER_DUP_FIELDNAME') {
                        console.log(`   ⏭  Column ${col.name} already exists.`);
                    } else {
                        throw e;
                    }
                }
            } else {
                console.log(`   ⏭  Column ${col.name} already exists.`);
            }
        }

        // 3. Seed daily_streak_logs from existing habit_reduction_logs (tobacco_free)
        console.log("\n3. Seeding daily_streak_logs from habit_reduction_logs...");
        const [existingSeeds] = await db.execute(`SELECT COUNT(*) as c FROM daily_streak_logs WHERE streak_type = 'tobacco_free'`);
        if (existingSeeds[0].c === 0) {
            // Days with 0 tobacco = tobacco_free completed
            // Days with > 0 tobacco = not completed
            await db.execute(`
                INSERT IGNORE INTO daily_streak_logs (patient_id, streak_type, log_date, is_completed)
                SELECT patient_id, 'tobacco_free', DATE(entry_datetime), 
                       CASE WHEN SUM(tobacco_count) = 0 THEN TRUE ELSE FALSE END
                FROM habit_reduction_logs
                GROUP BY patient_id, DATE(entry_datetime)
            `);
            console.log("   ✅ Seeded tobacco_free logs from habit_reduction_logs.");
        } else {
            console.log("   ⏭  Already seeded.");
        }

        // 4. Seed physio streak logs from medication_logs (exercise type)
        // If no physiotherapy_logs table, we use medication_logs as proxy
        console.log("4. Checking for physiotherapy data sources...");
        try {
            const [tables] = await db.execute(`SHOW TABLES LIKE 'physiotherapy_logs'`);
            if (tables.length > 0) {
                console.log("   Found physiotherapy_logs table. Seeding...");
                await db.execute(`
                    INSERT IGNORE INTO daily_streak_logs (patient_id, streak_type, log_date, is_completed)
                    SELECT patient_id, 'physio', DATE(created_at), TRUE
                    FROM physiotherapy_logs
                `);
            } else {
                console.log("   ⏭  No physiotherapy_logs table found. Skipping physio seed.");
            }
        } catch (e) {
            console.log("   ⏭  physiotherapy_logs not available.");
        }

        // 5. Recalculate health_streaks summary
        console.log("\n5. Recalculating health_streaks summary cache...");
        const [patients] = await db.execute(`SELECT DISTINCT patient_id FROM daily_streak_logs`);
        for (const p of patients) {
            const pid = p.patient_id;
            const types = ['tobacco_free', 'physio'];
            for (const stype of types) {
                // Calculate current streak
                const [logs] = await db.execute(`
                    SELECT log_date, is_completed FROM daily_streak_logs
                    WHERE patient_id = ? AND streak_type = ?
                    ORDER BY log_date DESC
                `, [pid, stype]);

                let currentStreak = 0;
                for (const log of logs) {
                    if (log.is_completed) {
                        currentStreak++;
                    } else {
                        break;
                    }
                }

                // Calculate longest streak
                let longestStreak = 0;
                let tempStreak = 0;
                const sortedLogs = [...logs].reverse();
                for (const log of sortedLogs) {
                    if (log.is_completed) {
                        tempStreak++;
                        longestStreak = Math.max(longestStreak, tempStreak);
                    } else {
                        tempStreak = 0;
                    }
                }

                // Upsert
                await db.execute(`
                    INSERT INTO health_streaks (patient_id, streak_type, current_streak, longest_streak, last_updated, streak_status)
                    VALUES (?, ?, ?, ?, CURDATE(), 'active')
                    ON DUPLICATE KEY UPDATE 
                        current_streak = VALUES(current_streak),
                        longest_streak = VALUES(longest_streak),
                        last_updated = CURDATE(),
                        streak_status = IF(VALUES(current_streak) > 0, 'active', 'broken')
                `, [pid, stype, currentStreak, longestStreak]);
            }
            console.log(`   ✅ Updated streaks for patient ${pid}`);
        }

        console.log("\n=== Migration Complete ===");
    } catch (err) {
        console.error("Migration Error:", err);
    }
    process.exit();
}

migrateStreaks();
