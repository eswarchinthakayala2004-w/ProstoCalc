const db = require('./db.js');

async function setupExerciseTables() {
    try {
        console.log('🚀 Updating exercise definitions with better icons...');

        // Clear existing exercises to re-seed with better icons
        await db.query('DELETE FROM exercises');
        await db.query('ALTER TABLE exercises AUTO_INCREMENT = 1');

        const seedExercises = [
            ['Mouth Opening Stretch', 'Slowly open your mouth as wide as possible without pain. Hold for 5 seconds.', 30, 5, 'mouth.fill'],
            ['Cheek Puffing', 'Puff both cheeks with air and hold. Shift air from side to side.', 45, 10, 'face.smiling.fill'],
            ['Tongue Elevation', 'Place the tip of your tongue behind upper teeth and slide it back.', 30, 5, 'waveform.path.ecg.rectangle.fill'],
            ['Side-to-Side Jaw Move', 'Slowly move your lower jaw to the left, then to the right.', 40, 8, 'arrow.left.and.right.circle.fill']
        ];

        for (const ex of seedExercises) {
            await db.query(
                'INSERT INTO exercises (name, instruction, duration_seconds, reps, icon_name) VALUES (?, ?, ?, ?, ?)',
                ex
            );
        }

        console.log('✅ Exercises updated with standard SF Symbols!');
    } catch (error) {
        console.error('❌ Error updating exercise tables:', error);
    } finally {
        process.exit(0);
    }
}

setupExerciseTables();
