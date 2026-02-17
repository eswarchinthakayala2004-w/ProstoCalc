import SwiftUI

struct ConsultationCalendarView: View {
    @Environment(\.dismiss) var dismiss
    let role: String // "DENTIST" or "PATIENT"
    let userId: Int
    
    @State private var currentMonth = Date()
    @State private var events: [[String: Any]] = []
    @State private var selectedDate: Date? = nil
    @State private var showDayDetail = false
    @State private var isLoading = false
    
    // Status & View Mode
    @State private var statusFilter: String = "ALL"
    @State private var viewMode: Int = 0 // 0: Month, 1: Week
    
    private let calendar = Calendar.current
    private let daysOfWeek = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
    
    var body: some View {
        ZStack {
            DentalBackgroundView(animate: true, isDentist: role == "DENTIST")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Professional Header
                headerView
                
                ScrollView {
                    VStack(spacing: 25) {
                        // Calendar Card
                        VStack(spacing: 20) {
                            monthSwitcher
                            
                            // Days Header
                            HStack {
                                ForEach(daysOfWeek, id: \.self) { day in
                                    Text(day)
                                        .font(.system(size: 10, weight: .black))
                                        .foregroundColor(.secondary.opacity(0.6))
                                        .frame(maxWidth: .infinity)
                                }
                            }
                            
                            calendarGrid
                        }
                        .padding(25)
                        .background(Color.white.opacity(0.8))
                        .cornerRadius(30)
                        .shadow(color: .black.opacity(0.05), radius: 20, x: 0, y: 10)
                        
                        // Legend / Activity Snapshot
                        if role == "DENTIST" {
                            dentistLegend
                        } else {
                            patientLegend
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .bold))
                }
            }
        }
        .onAppear(perform: loadEvents)
        .sheet(isPresented: $showDayDetail) {
            if let date = selectedDate {
                DayDetailView(
                    date: date,
                    role: role,
                    userId: userId,
                    events: eventsForDate(date)
                )
            }
        }
    }
    
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(role == "DENTIST" ? "CLINICAL SCHEDULE" : "MY VISITS")
                    .font(.system(size: 10, weight: .black))
                    .tracking(2)
                    .foregroundColor(.secondary)
                
                Text(monthYearString(from: currentMonth))
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundColor(.dentalDarkBlue)
            }
            Spacer()
            
            if role == "DENTIST" {
                HStack(spacing: 12) {
                    Picker("Mode", selection: $viewMode) {
                        Text("MONTH").tag(0)
                        Text("WEEK").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 120)

                    Menu {
                        Button("All Statuses") { statusFilter = "ALL" }
                        Button("Completed Only") { statusFilter = "visited" }
                        Button("Scheduled Only") { statusFilter = "scheduled" }
                        Button("Postponed/Missed") { statusFilter = "postponed" }
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.indigo)
                    }
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.5))
    }
    
    private var monthSwitcher: some View {
        HStack {
            Button(action: { changeMonth(by: -1) }) {
                Image(systemName: "chevron.left.circle.fill")
                    .foregroundColor(.indigo)
                    .font(.title2)
            }
            Spacer()
            Text(monthString(from: currentMonth).uppercased())
                .font(.system(size: 14, weight: .black))
                .tracking(1)
            Spacer()
            Button(action: { changeMonth(by: 1) }) {
                Image(systemName: "chevron.right.circle.fill")
                    .foregroundColor(.indigo)
                    .font(.title2)
            }
        }
        .padding(.horizontal, 10)
    }
    
    private var calendarGrid: some View {
        let allDays = generateDaysInMonth(for: currentMonth)
        let days: [Date?] = {
            if viewMode == 0 { return allDays }
            // Weekly logic: filter for today's week
            let today = Date()
            guard let weekRange = calendar.dateInterval(of: .weekOfYear, for: today) else { return [] }
            return allDays.filter { date in
                guard let d = date else { return false }
                return d >= weekRange.start && d < weekRange.end
            }
        }()
        
        let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 7)
        
        return LazyVGrid(columns: columns, spacing: 15) {
            ForEach(days, id: \.self) { date in
                if let date = date {
                    DayCell(
                        date: date,
                        isToday: calendar.isDateInToday(date),
                        events: eventsForDate(date),
                        role: role
                    )
                    .onTapGesture {
                        self.selectedDate = date
                        self.showDayDetail = true
                    }
                } else {
                    Color.clear.frame(height: 50)
                }
            }
        }
    }
    
    private var dentistLegend: some View {
        HStack(spacing: 15) {
            LegendItem(color: .green, label: "Visited")
            LegendItem(color: .blue, label: "Scheduled")
            LegendItem(color: .orange, label: "Today")
            LegendItem(color: .purple, label: "Custom Slots")
        }
        .padding()
        .background(Color.white.opacity(0.6))
        .cornerRadius(15)
    }
    
    private var patientLegend: some View {
        HStack(spacing: 25) {
            HStack(spacing: 6) {
                Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                Text("Completed").font(.system(size: 10, weight: .bold))
            }
            HStack(spacing: 6) {
                Image(systemName: "clock.fill").foregroundColor(.blue)
                Text("Upcoming").font(.system(size: 10, weight: .bold))
            }
            HStack(spacing: 6) {
                Image(systemName: "exclamationmark.triangle.fill").foregroundColor(.orange)
                Text("Postponed").font(.system(size: 10, weight: .bold))
            }
        }
        .padding()
        .background(Color.white.opacity(0.6))
        .cornerRadius(15)
    }

    // Logic
    private func loadEvents() {
        isLoading = true
        let components = calendar.dateComponents([.month, .year], from: currentMonth)
        APIService.getCalendarEvents(
            role: role,
            userId: userId,
            month: components.month ?? 1,
            year: components.year ?? 2024
        ) { result in
            DispatchQueue.main.async {
                self.isLoading = false
                if case .success(let data) = result {
                    self.events = data
                }
            }
        }
    }
    
    private func eventsForDate(_ date: Date) -> [[String: Any]] {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateStr = formatter.string(from: date)
        
        var filtered = events.filter { event in
            // Use event_date from server if available, fallback to scheduled_date
            if let serverEventDate = event["event_date"] as? String {
                return serverEventDate == dateStr
            }
            guard let scheduled = event["scheduled_date"] as? String else { return false }
            let datePart = scheduled.prefix(10)
            return datePart == dateStr
        }
        
        if role == "DENTIST" && statusFilter != "ALL" {
            filtered = filtered.filter { ($0["visit_status"] as? String) == statusFilter }
        }
        
        return filtered
    }
    
    private func changeMonth(by amount: Int) {
        if let newMonth = calendar.date(byAdding: .month, value: amount, to: currentMonth) {
            currentMonth = newMonth
            loadEvents()
        }
    }
    
    private func generateDaysInMonth(for date: Date) -> [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: date),
              let firstOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: date)) else { return [] }
        
        let firstWeekday = calendar.component(.weekday, from: firstOfMonth)
        var days: [Date?] = Array(repeating: nil, count: firstWeekday - 1)
        
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstOfMonth) {
                days.append(date)
            }
        }
        
        return days
    }
    
    private func monthYearString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }
    
    private func monthString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter.string(from: date)
    }
}

struct DayCell: View {
    let date: Date
    let isToday: Bool
    let events: [[String: Any]]
    let role: String
    
    var body: some View {
        VStack(spacing: 6) {
            Text("\(Calendar.current.component(.day, from: date))")
                .font(.system(size: 14, weight: isToday ? .black : .bold))
                .foregroundColor(isToday ? .white : .primary)
                .frame(width: 30, height: 30)
                .background(isToday ? Color.orange : Color.clear)
                .clipShape(Circle())
            
            HStack(spacing: 3) {
                if role == "DENTIST" {
                    // Logic for dentist dots
                    let appointmentEvents = events.filter { ($0["event_type"] as? String) != "SLOT" }
                    let slotEvents = events.filter { ($0["event_type"] as? String) == "SLOT" }
                    
                    // Show dots for appointments (by status)
                    let statuses = Array(Set(appointmentEvents.compactMap { $0["visit_status"] as? String }))
                    ForEach(statuses.prefix(3), id: \.self) { status in
                        Circle()
                            .fill(colorForStatus(status.lowercased()))
                            .frame(width: 6, height: 6)
                    }
                    
                    // Show dots for slots (by color)
                    ForEach(slotEvents.indices, id: \.self) { i in
                        if i < 2 { // Max 2 slot dots
                            Circle()
                                .fill(Color(hex: slotEvents[i]["color_code"] as? String ?? "#0D9488"))
                                .frame(width: 6, height: 6)
                        }
                    }
                } else {
                    // Patient Icons
                    if let first = events.first {
                        let isRequest = (first["event_type"] as? String) == "REQUEST"
                        let status = (first["visit_status"] as? String ?? "pending").lowercased()
                        Image(systemName: isRequest ? "clock.badge.exclamationmark.fill" : iconForPatientStatus(status))
                            .font(.system(size: 10))
                            .foregroundColor(colorForStatus(status))
                    }
                }
            }
            .frame(height: 12)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
    
    private func colorForStatus(_ status: String) -> Color {
        switch status.lowercased() {
        case "visited", "completed": return .green
        case "scheduled", "approved": return .blue
        case "arrived", "in_progress": return .purple
        case "postponed", "not_visited", "rejected": return .red
        case "pending": return .orange
        default: return .secondary
        }
    }
    
    private func iconForPatientStatus(_ status: String) -> String {
        switch status {
        case "visited": return "checkmark.circle.fill"
        case "postponed": return "exclamationmark.triangle.fill"
        default: return "clock.fill"
        }
    }
}

struct LegendItem: View {
    let color: Color
    let label: String
    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label).font(.system(size: 9, weight: .bold))
        }
    }
}

// MARK: - Day Detail View
struct DayDetailView: View {
    let date: Date
    let role: String
    let userId: Int
    let events: [[String: Any]]
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                DentalBackgroundView(animate: false, isDentist: role == "DENTIST")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Header Summary
                        summaryHeader
                        
                        Text("APPOINTMENT LOG")
                            .font(.system(size: 10, weight: .black))
                            .tracking(2)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                        
                        if events.isEmpty {
                            VStack(spacing: 15) {
                                Image(systemName: "calendar.badge.exclamationmark")
                                    .font(.system(size: 40))
                                    .foregroundColor(.secondary.opacity(0.3))
                                Text("No clinical activity scheduled for this day.")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 100)
                        } else {
                            ForEach(events.indices, id: \.self) { index in
                                let event = events[index]
                                if (event["event_type"] as? String) == "SLOT" {
                                    SlotCard(slot: event)
                                } else if role == "DENTIST" {
                                    DentistVisitCard(event: event)
                                } else {
                                    PatientVisitCard(event: event)
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle(dateString(from: date))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                        .font(.system(size: 16, weight: .bold))
                }
            }
        }
    }
    
    private var summaryHeader: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("DAILY CAPACITY")
                        .font(.system(size: 8, weight: .black))
                        .foregroundColor(.white.opacity(0.8))
                    Text("\(events.count) Total Clusters")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                }
                Spacer()
                Image(systemName: "checklist")
                    .foregroundColor(.white)
                    .font(.title2)
            }
            .padding(20)
            .background(LinearGradient(colors: [role == "DENTIST" ? .indigo : .blue, Color(hex: "1E1B4B")], startPoint: .topLeading, endPoint: .bottomTrailing))
            .cornerRadius(20)
        }
        .padding(.horizontal)
    }
    
    private func dateString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, d MMMM"
        return formatter.string(from: date)
    }
}

struct DentistVisitCard: View {
    let event: [String: Any]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            let isRequest = (event["event_type"] as? String) == "REQUEST"
            
            HStack {
                if isRequest {
                    Label("PENDING REQUEST", systemImage: "clock.badge.exclamationmark")
                        .font(.system(size: 10, weight: .black))
                        .foregroundColor(.orange)
                } else {
                    let time = event["scheduled_time"] as? String ?? "00:00"
                    Text(time.formattedTime())
                        .font(.system(size: 14, weight: .black, design: .rounded))
                        .foregroundColor(.indigo)
                }
                
                Spacer()
                
                ClinicalStatusBadge(status: (event["visit_status"] as? String ?? (isRequest ? "PENDING" : "scheduled")).uppercased())
            }
            
            VStack(alignment: .leading, spacing: 5) {
                Text(event["patient_name"] as? String ?? "Unknown Patient")
                    .font(.system(size: 18, weight: .black, design: .rounded))
                
                Text(event["request_type"] as? String ?? "General Consultation")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.secondary)
                
                if let priority = event["priority"] as? String, priority != "NORMAL" {
                    Text(priority)
                        .font(.system(size: 8, weight: .black))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(priority == "EMERGENCY" ? Color.red : Color.orange)
                        .foregroundColor(.white)
                        .cornerRadius(4)
                }
            }
            
            Divider()
            
            HStack {
                NavigationLink(destination: ConsultationOverviewView(
                    requestId: event["request_id"] as? Int ?? 0,
                    patientId: event["patient_id"] as? Int ?? 0,
                    dentistId: event["dentist_id"] as? Int ?? 0,
                    patientName: event["patient_name"] as? String ?? "",
                    dentistName: event["dentist_name"] as? String ?? "",
                    chatId: (event["chat_id"] as? Int) ?? Int(event["chat_id"] as? String ?? "0") ?? 0,
                    role: "DENTIST",
                    status: event["request_status"] as? String ?? "PENDING"
                )) {
                    Label("View Record", systemImage: "doc.text.fill")
                        .font(.system(size: 12, weight: .bold))
                }
                .buttonStyle(.borderedProminent)
                .tint(.indigo)
                
                Spacer()
                
                if (event["visit_status"] as? String) == "postponed" {
                    Button(action: {}) {
                        Text("Reschedule")
                            .font(.system(size: 12, weight: .black))
                            .foregroundColor(.red)
                    }
                }
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.04), radius: 10, y: 5)
    }
}

struct PatientVisitCard: View {
    let event: [String: Any]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            let isRequest = (event["event_type"] as? String) == "REQUEST"
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    if isRequest {
                        Text("REQUEST SENT")
                            .font(.system(size: 14, weight: .black, design: .rounded))
                            .foregroundColor(.orange)
                    } else {
                        let time = event["scheduled_time"] as? String ?? "00:00"
                        Text(time.formattedTime())
                            .font(.system(size: 20, weight: .black, design: .rounded))
                            .foregroundColor(.blue)
                    }
                    Text(isRequest ? "Pending Review" : "Session Time")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    let badgeStatus = isRequest ? (event["request_status"] as? String ?? "PENDING") : (event["visit_status"] as? String ?? "scheduled")
                    ClinicalStatusBadge(status: badgeStatus.uppercased())
                    
                    if let newDate = event["original_date"] as? String {
                        Text("Rescheduled")
                            .font(.system(size: 9, weight: .black))
                            .foregroundColor(.orange)
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 12) {
                    Circle().fill(Color.blue.opacity(0.1)).frame(width: 40, height: 40)
                        .overlay(Image(systemName: "person.fill").foregroundColor(.blue))
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(event["dentist_name"] as? String ?? "Unknown Clinician")
                            .font(.system(size: 16, weight: .black, design: .rounded))
                        Text(event["clinic_name"] as? String ?? "Dental Clinic")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.secondary)
                    }
                }
                
                Text("PROCEUDRE: \(event["request_type"] as? String ?? "Initial Assessment")")
                    .font(.system(size: 11, weight: .black))
                    .padding(.top, 5)
                
                NavigationLink(destination: ConsultationOverviewView(
                    requestId: event["request_id"] as? Int ?? 0,
                    patientId: event["patient_id"] as? Int ?? 0,
                    dentistId: event["dentist_id"] as? Int ?? 0,
                    patientName: event["patient_name"] as? String ?? "",
                    dentistName: event["dentist_name"] as? String ?? "",
                    chatId: (event["chat_id"] as? Int) ?? Int(event["chat_id"] as? String ?? "0") ?? 0,
                    role: "PATIENT",
                    status: event["request_status"] as? String ?? "PENDING"
                )) {
                    HStack {
                        Text("VIEW CLINICAL HUB")
                        Image(systemName: "chevron.right")
                    }
                    .font(.system(size: 10, weight: .black))
                    .foregroundColor(.blue)
                    .padding(.top, 8)
                }
            }
        }
        .padding(25)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.06), radius: 15, y: 8)
    }
}

struct ClinicalStatusBadge: View {
    let status: String
    
    var color: Color {
        switch status.lowercased() {
        case "visited", "completed": return .green
        case "scheduled": return .blue
        case "arrived", "in_progress": return .purple
        case "postponed", "not_visited", "rejected": return .red
        case "pending": return .orange
        case "cancelled": return .gray
        default: return .secondary
        }
    }
    
    var body: some View {
        Text(status)
            .font(.system(size: 8, weight: .black))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.1))
            .foregroundColor(color)
            .clipShape(Capsule())
    }
}


struct SlotCard: View {
    let slot: [String: Any]
    
    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(hex: slot["color_code"] as? String ?? "#0D9488"))
                .frame(width: 4)
                .frame(maxHeight: .infinity)
            
            VStack(alignment: .leading, spacing: 4) {
                Text((slot["slot_label"] as? String ?? "Custom Slot").uppercased())
                    .font(.system(size: 10, weight: .black))
                    .tracking(1)
                    .foregroundColor(.secondary)
                
                Text((slot["patient_name"] as? String ?? slot["slot_label"] as? String ?? "Block").capitalized)
                    .font(.system(size: 16, weight: .black, design: .rounded))
                    .foregroundColor(.primary)
                
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                    Text("\(slot["scheduled_time"] as? String ?? "") - \(slot["end_time"] as? String ?? "")")
                }
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.gray)
            }
            Spacer()
            
            if (slot["visit_status"] as? String) == "blocked" {
                Image(systemName: "lock.fill")
                    .foregroundColor(.gray)
            } else {
                Image(systemName: "calendar.badge.clock")
                    .foregroundColor(Color(hex: slot["color_code"] as? String ?? "#0D9488"))
            }
        }
        .padding(15)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }
}
