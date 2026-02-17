const db = require('./db');
async function run() {
    try {
        const user_id = 7; // Assuming patient 7 or dentist 1
        const month = 2;
        const year = 2026;

        // Dentist 1
        console.log("--- DENTIST 1 CALENDAR DATA ---");
        const sqlD = `
                (SELECT a.*, p.full_name as patient_name, r.request_message as request_type,
                       r.patient_id, r.dentist_id, r.status as request_status,
                       d.full_name as dentist_name, 'APPOINTMENT' as event_type, 
                       DATE_FORMAT(a.scheduled_date, '%Y-%m-%d') as event_date
                FROM appointments a
                JOIN consultation_requests r ON a.request_id = r.id
                JOIN patients p ON r.patient_id = p.id
                JOIN dentists d ON r.dentist_id = d.id
                WHERE r.dentist_id = 1 
                AND MONTH(a.scheduled_date) = 2 
                AND YEAR(a.scheduled_date) = 2026
                )
                UNION ALL
                (SELECT NULL as id, r.id as request_id, r.requested_at as scheduled_date, NULL as scheduled_time, 
                       NULL as duration_minutes, r.status as status, r.requested_at as created_at, 
                       'pending' as visit_status, 'initial' as visit_type, NULL as rescheduled_from, 
                       NULL as dentist_notes, r.requested_at as updated_at, NULL as check_in_time, 
                       NULL as actual_start_time, NULL as actual_end_time, 'NORMAL' as priority, 
                       'CONSULTATION' as visit_category, p.full_name as patient_name, r.request_message as request_type,
                       r.patient_id, r.dentist_id, r.status as request_status,
                       d.full_name as dentist_name, 'REQUEST' as event_type, 
                       DATE_FORMAT(r.requested_at, '%Y-%m-%d') as event_date
                FROM consultation_requests r
                JOIN patients p ON r.patient_id = p.id
                JOIN dentists d ON r.dentist_id = d.id
                WHERE r.dentist_id = 1 
                AND r.status = 'PENDING'
                AND MONTH(r.requested_at) = 2 
                AND YEAR(r.requested_at) = 2026
                )
        `;
        const [rowsD] = await db.execute(sqlD);
        console.log(rowsD.map(r => ({ type: r.event_type, date: r.event_date, scheduled: r.scheduled_date })));

        process.exit(0);
    } catch (err) {
        console.error(err);
        process.exit(1);
    }
}
run();
