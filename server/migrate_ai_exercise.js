const db = require('./db.js');

async function setupAITable() {
    try {
        console.log('🚀 Setting up Exercise AI Insights table...');

        await db.query(`
            CREATE TABLE IF NOT EXISTS exercise_ai_insights (
                id INT AUTO_INCREMENT PRIMARY KEY,
                user_id INT NOT NULL,
                analysis TEXT NOT NULL,
                improvement_tips TEXT,
                precautions TEXT,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                INDEX (user_id)
            )
        `);

        console.log('✅ AI table created successfully!');
    } catch (error) {
        console.error('❌ Error creating AI table:', error);
    } finally {
        process.exit(0);
    }
}

setupAITable();
