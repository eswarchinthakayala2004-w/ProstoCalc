const db = require('./db');
async function run() {
    try {
        console.log("--- Querying consultation_requests for sample IDs ---");
        const [requests] = await db.execute("SELECT id, patient_id, dentist_id, status FROM consultation_requests LIMIT 5");
        console.log(requests);

        const [appointments] = await db.execute("SELECT id, request_id, scheduled_date FROM appointments LIMIT 5");
        console.log(appointments);

        if (requests.length > 0) {
            const req = requests[0];
            const dentist_id = req.dentist_id;
            const patient_id = req.patient_id;

            // Test get_calendar_events logic for Dentist
            console.log(`\n--- Simulating Calendar Fetch for Dentist ID: ${dentist_id} ---`);
            const m = 2;//new Date().getMonth() + 1; // Assuming February for consistency with previous logs
            const y = 2026;//new Date().getFullYear();

            const sql = `
                (SELECT a.id, a.scheduled_date, 
                       (SELECT id FROM chats WHERE appointment_id = a.id LIMIT 1) as chat_id,
                       'APPOINTMENT' as event_type
                FROM appointments a
                JOIN consultation_requests r ON a.request_id = r.id
                WHERE r.dentist_id = ? 
                AND MONTH(a.scheduled_date) = ? 
                AND YEAR(a.scheduled_date) = ?
                )
                UNION ALL
                (SELECT NULL as id, r.requested_at as scheduled_date, 
                       NULL as chat_id, 'REQUEST' as event_type
                FROM consultation_requests r
                WHERE r.dentist_id = ? 
                AND r.status = 'PENDING'
                AND MONTH(r.requested_at) = ? 
                AND YEAR(r.requested_at) = ?
                )
            `;
            const [rows] = await db.execute(sql, [dentist_id, m, y, dentist_id, m, y]);
            console.log(rows);
        }

        process.exit(0);
    } catch (err) {
        console.error(err);
        process.exit(1);
    }
}
run();
