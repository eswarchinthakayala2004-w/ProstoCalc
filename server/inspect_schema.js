const db = require('./db');

async function inspectSchema() {
    try {
        console.log("--- treatment_plans ---");
        const [rows1] = await db.execute("DESC treatment_plans");
        console.table(rows1);

        console.log("--- treatment_plan_items ---");
        const [rows2] = await db.execute("DESC treatment_plan_items");
        console.table(rows2);

        console.log("--- treatment_catalog ---");
        const [rows3] = await db.execute("DESC treatment_catalog");
        console.table(rows3);

        console.log("--- ai_chats ---");
        const [rows4] = await db.execute("DESC ai_chats");
        console.table(rows4);

        process.exit(0);
    } catch (err) {
        console.error(err);
        process.exit(1);
    }
}

inspectSchema();
