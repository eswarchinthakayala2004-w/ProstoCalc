const db = require('./db');
async function run() {
    try {
        console.log("--- Notifications ---");
        const [notifications] = await db.execute("SELECT * FROM notifications LIMIT 5");
        console.log(notifications);

        console.log("\n--- Appointments ---");
        const [appointments] = await db.execute("SELECT * FROM appointments LIMIT 5");
        console.log(appointments);

        process.exit(0);
    } catch (err) {
        console.error(err);
        process.exit(1);
    }
}
run();
