const db = require('./db');
async function run() {
    try {
        const [rows] = await db.execute("SELECT * FROM ai_chats ORDER BY id DESC LIMIT 10");
        console.log(JSON.stringify(rows, null, 2));
        process.exit(0);
    } catch (err) {
        console.error(err);
        process.exit(1);
    }
}
run();
