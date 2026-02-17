const db = require('./db.js');

async function setupExerciseTables() {
    try {
        console.log('🚀 Setting up exercise tables...');

        // 1. Table for available exercises
        await db.query(`
            CREATE TABLE IF NOT EXISTS exercises (
                id INT AUTO_INCREMENT PRIMARY KEY,
                name VARCHAR(255) NOT NULL,
                instruction TEXT,
                duration_seconds INT DEFAULT 30,
                reps INT DEFAULT 5,
                icon_name VARCHAR(100),
                category VARCHAR(100),
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        `);

        // 2. Table for exercise completion logs
        await db.query(`
            CREATE TABLE IF NOT EXISTS exercise_logs (
                id INT AUTO_INCREMENT PRIMARY KEY,
                user_id INT NOT NULL,
                exercise_id INT NOT NULL,
                completion_date DATE NOT NULL,
                completed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                duration_performed INT,
                reps_performed INT,
                status ENUM('completed', 'partial', 'skipped') DEFAULT 'completed',
                INDEX (user_id),
                INDEX (completion_date)
            )
        `);

        // 3. Table for patient mouth opening measurements
        await db.query(`
            CREATE TABLE IF NOT EXISTS patient_mouth_measurements (
                id INT AUTO_INCREMENT PRIMARY KEY,
                user_id INT NOT NULL,
                measurement_mm DECIMAL(5,2) NOT NULL,
                measurement_date DATE NOT NULL,
                logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                INDEX (user_id),
                INDEX (measurement_date)
            )
        `);

        // Seed some initial exercises if empty
        const [rows] = await db.query('SELECT COUNT(*) as count FROM exercises');
        if (rows[0].count === 0) {
            console.log('🌱 Seeding initial exercises...');
            const seedExercises = [
                ['Mouth Opening Stretch', 'Slowly open your mouth as wide as possible without pain. Hold for 5 seconds.', 30, 5, 'mouth.stretch'],
                ['Cheek Puffing', 'Puff both cheeks with air and hold. Shift air from side to side.', 45, 10, 'face.puff'],
                ['Tongue Elevation', 'Place the tip of your tongue behind upper teeth and slide it back.', 30, 5, 'tongue.up'],
                ['Side-to-Side Jaw Move', 'Slowly move your lower jaw to the left, then to the right.', 40, 8, 'jaw.side']
            ];
            
            for (const ex of seedExercises) {
                await db.query(
                    'INSERT INTO exercises (name, instruction, duration_seconds, reps, icon_name) VALUES (?, ?, ?, ?, ?)',
                    ex
                );
            }
        }

        console.log('✅ Exercise tables setup successfully!');
    } catch (error) {
        console.error('❌ Error setting up exercise tables:', error);
    } finally {
        process.exit(0);
    }
}

setupExerciseTables();
