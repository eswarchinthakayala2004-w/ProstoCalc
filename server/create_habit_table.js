const db = require('./db');

async function createTable() {
    try {
        await db.execute(`
            CREATE TABLE IF NOT EXISTS habit_risk_analysis (
                id INT AUTO_INCREMENT PRIMARY KEY,
                patient_id INT NOT NULL,
                tobacco_per_day INT DEFAULT 0,
                tobacco_years INT DEFAULT 0,
                areca_per_day INT DEFAULT 0,
                areca_years INT DEFAULT 0,
                alcohol BOOLEAN DEFAULT FALSE,
                mouth_opening_mm FLOAT DEFAULT 0,
                current_grade VARCHAR(20) DEFAULT '',
                calculated_risk_multiplier FLOAT DEFAULT 1.0,
                fibrosis_risk_percent FLOAT DEFAULT 0,
                counseling_level VARCHAR(50) DEFAULT 'Low',
                created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (patient_id) REFERENCES patients(id)
            )
        `);
        console.log('✅ habit_risk_analysis table created successfully.');
        process.exit(0);
    } catch (err) {
        console.error('❌ Error creating table:', err.message);
        process.exit(1);
    }
}

createTable();
