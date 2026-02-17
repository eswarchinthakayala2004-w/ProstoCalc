const db = require('./db');
async function run() {
    try {
        const [rows] = await db.execute("SHOW CREATE TABLE ai_chats");
        console.log(rows[0]['Create Table']);
        process.exit(0);
    } catch (err) {
        console.error(err);
        process.exit(1);
    }
}
run();
