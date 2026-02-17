import SwiftUI

struct DentistScheduleView: View {
    @AppStorage("dentist_id") var dentistId: Int = 0
    var consultationMode: String = "FULL"
    @State private var selectedDate = Date()
    @State private var appointments: [[String: Any]] = []
    @State private var slots: [[String: Any]] = []
    @State private var isLoading = false
    
    @State private var selectedAppointment: [String: Any]?
    @State private var showStatusActionSheet = false
    @State private var showRescheduleSheet = false
    @State private var showAddSlotSheet = false
    
    // New Slot state
    @State private var newSlotStart = Date()
    @State private var newSlotEnd = Date()
    @State private var newSlotLabel = ""
    @State private var selectedSlotColor = Color.teal
    
    // Toast state
    @State private var showToast = false
    @State private var toastMessage = ""
    
    // Rescheduling state
    @State private var newDate = Date()
    @State private var rescheduleReason = ""
    
    var body: some View {
        ZStack {
            DentalBackgroundView(animate: true, isDentist: true)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                header
                
                datePickerRow
                
                if isLoading {
                    Spacer()
                    VStack(spacing: 15) {
                        ProgressView()
                            .tint(.teal)
                        Text("SYNCHRONIZING CLINICAL DATA...")
                            .font(.system(size: 10, weight: .black))
                            .foregroundColor(.teal.opacity(0.7))
                    }
                    Spacer()
                } else {
                    ScrollView {
                        VStack(spacing: 25) {
                            if appointments.isEmpty && slots.isEmpty {
                                emptyState
                            } else {
                                if !appointments.isEmpty {
                                    VStack(alignment: .leading, spacing: 15) {
                                        HStack {
                                            Text("CLINICAL QUEUE")
                                                .font(.system(size: 10, weight: .black))
                                                .tracking(2)
                                                .foregroundColor(.secondary)
                                            Spacer()
                                            Text("\(appointments.count) VISITS")
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundColor(.teal)
                                        }
                                        .padding(.horizontal, 25)
                                        
                                        ForEach(appointments.indices, id: \.self) { index in
                                            appointmentCard(appointments[index])
                                        }
                                    }
                                }
                                
                                if !slots.isEmpty {
                                    VStack(alignment: .leading, spacing: 15) {
                                        Text("AVAILABLE OPERATORY SLOTS")
                                            .font(.system(size: 10, weight: .black))
                                            .tracking(2)
                                            .foregroundColor(.secondary)
                                            .padding(.horizontal, 25)
                                        
                                        ForEach(slots.indices, id: \.self) { index in
                                            slotCard(slots[index])
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.vertical, 20)
                    }
                }
            }
            
            // Professional Feedback Toast
            if showToast {
                VStack {
                    Spacer()
                    HStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.white)
                        Text(toastMessage)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 25)
                    .padding(.vertical, 14)
                    .background(Color.dentalDarkBlue)
                    .clipShape(Capsule())
                    .shadow(color: .black.opacity(0.1), radius: 10, y: 5)
                    .padding(.bottom, 50)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                .animation(.spring(), value: showToast)
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        showToast = false
                    }
                }
            }
        }
        .onAppear(perform: loadSchedule)
        .onChange(of: selectedDate) { _ in loadSchedule() }
        .actionSheet(isPresented: $showStatusActionSheet) {
            ActionSheet(
                title: Text("Clinical Status Control"),
                message: Text("Update the progressive status for \(selectedAppointment?["patient_name"] as? String ?? "the patient")."),
                buttons: statusButtons()
            )
        }
        .sheet(isPresented: $showRescheduleSheet) {
            rescheduleView
        }
        .sheet(isPresented: $showAddSlotSheet) {
            addSlotView
        }
    }

    private var addSlotView: some View {
        NavigationView {
            Form {
                Section(header: Text("Slot Details")) {
                    TextField("Slot Label (e.g. Molar Surgery)", text: $newSlotLabel)
                    DatePicker("Start Time", selection: $newSlotStart, displayedComponents: .hourAndMinute)
                    DatePicker("End Time", selection: $newSlotEnd, displayedComponents: .hourAndMinute)
                }
                
                Section(header: Text("Visual Indicator")) {
                    ColorPicker("Tag Color", selection: $selectedSlotColor)
                }
                
                Section {
                    Button(action: addScheduleSlot) {
                        Text("Allocate Clinical Slot")
                            .frame(maxWidth: .infinity)
                            .bold()
                            .foregroundColor(.white)
                    }
                    .listRowBackground(Color.teal)
                }
            }
            .navigationTitle("New Schedule Slot")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showAddSlotSheet = false }
                }
            }
        }
    }
    private func statusButtons() -> [ActionSheet.Button] {
        let currentStatus = selectedAppointment?["visit_status"] as? String ?? "scheduled"
        var buttons: [ActionSheet.Button] = []
        
        switch currentStatus {
        case "scheduled":
            buttons.append(.default(Text("Mark Arrived (Checked-In)")) { updateStatus(to: "arrived") })
        case "arrived":
            buttons.append(.default(Text("Start Procedure (In-Chair)")) { updateStatus(to: "in_progress") })
        case "in_progress":
            buttons.append(.default(Text("Complete Visit (Checked-Out)")) { updateStatus(to: "visited") })
        default:
            break
        }
        
        buttons.append(.default(Text("Postpone / Reschedule")) { showRescheduleSheet = true })
        buttons.append(.default(Text("No Show / Not Visited")) { updateStatus(to: "not_visited") })
        buttons.append(.destructive(Text("Cancel Appointment")) { updateStatus(to: "cancelled") })
        buttons.append(.cancel())
        
        return buttons
    }
    
    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("CLINIC SCHEDULE")
                    .font(.system(size: 10, weight: .black))
                    .tracking(2)
                    .foregroundColor(.teal)
                Text(consultationMode == "CALCULATION_ONLY" ? "Clinical Estimations" : "Patient Flow Control")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.dentalDarkBlue)
            }
            Spacer()
            Button(action: { showAddSlotSheet = true }) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.teal)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 25)
        .padding(.bottom, 15)
    }
    
    private var datePickerRow: some View {
        HStack {
            DatePicker("", selection: $selectedDate, displayedComponents: .date)
                .labelsHidden()
                .accentColor(.teal)
            
            Spacer()
            
            Button(action: { selectedDate = Date() }) {
                Text("Today")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.teal)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.teal.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 15)
    }
    
    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "calendar.badge.minus")
                .font(.system(size: 50))
                .foregroundColor(.teal.opacity(0.3))
            Text("No operations scheduled for this node.")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.secondary)
        }
        .padding(.top, 100)
    }
    
    private func appointmentCard(_ app: [String: Any]) -> some View {
        let status = app["visit_status"] as? String ?? "scheduled"
        let category = app["visit_category"] as? String ?? "CONSULTATION"
        let priority = app["priority"] as? String ?? "NORMAL"
        
        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(app["patient_name"] as? String ?? "Patient")
                            .font(.system(size: 17, weight: .black, design: .rounded))
                        
                        if priority != "NORMAL" {
                            Text(priority)
                                .font(.system(size: 8, weight: .black))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.red.opacity(0.1))
                                .foregroundColor(.red)
                                .cornerRadius(4)
                        }
                    }
                    
                    Text(app["patient_email"] as? String ?? "No record email")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
                Spacer()
                statusBadge(status)
            }
            
            Divider().background(Color.teal.opacity(0.05))
            
            HStack(spacing: 15) {
                Label {
                    Text(app["scheduled_time"] as? String ?? "00:00")
                } icon: {
                    Image(systemName: "clock.fill").foregroundColor(.teal)
                }
                
                Label {
                    Text(category)
                } icon: {
                    Image(systemName: "stethoscope").foregroundColor(.teal)
                }
                
                Spacer()
                
                Button(action: {
                    selectedAppointment = app
                    showStatusActionSheet = true
                }) {
                    HStack(spacing: 6) {
                        Text("CONTROL")
                            .fixedSize(horizontal: true, vertical: false)
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 10))
                    }
                    .font(.system(size: 11, weight: .black))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color.teal)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .shadow(color: .teal.opacity(0.3), radius: 8, y: 4)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .font(.system(size: 12, weight: .bold))
            .foregroundColor(.dentalDarkBlue.opacity(0.7))
            
            if status == "arrived" || status == "in_progress" {
                Divider().background(Color.green.opacity(0.1))
                HStack {
                    Circle().fill(Color.green).frame(width: 6, height: 6)
                    Text(status == "arrived" ? "Patient in waiting area" : "Procedural node active")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.green)
                    Spacer()
                    
                    if status == "arrived" {
                        Button(action: { updateStatus(to: "in_progress", for: app) }) {
                            Text("START PROCEDURE")
                                .font(.system(size: 9, weight: .black))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Color.purple)
                                .foregroundColor(.white)
                                .cornerRadius(5)
                        }
                    } else if status == "in_progress" {
                        Button(action: { updateStatus(to: "visited", for: app) }) {
                            Text("COMPLETE VISIT")
                                .font(.system(size: 9, weight: .black))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Color.green)
                                .foregroundColor(.white)
                                .cornerRadius(5)
                        }
                    }
                }
                .padding(.top, 2)
            } else if status == "scheduled" {
                Divider().background(Color.blue.opacity(0.1))
                HStack {
                    Text("Patient not yet checked in")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.secondary)
                    Spacer()
                    Button(action: { updateStatus(to: "arrived", for: app) }) {
                        Text("CHECK-IN PATIENT")
                            .font(.system(size: 9, weight: .black))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(5)
                    }
                }
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.04), radius: 15, x: 0, y: 8)
        .padding(.horizontal, 20)
    }
    
    private func slotCard(_ slot: [String: Any]) -> some View {
        let status = slot["slot_status"] as? String ?? "available"
        let label = slot["slot_label"] as? String ?? "Clinical Slot"
        let startTime = slot["start_time"] as? String ?? "00:00"
        let endTime = slot["end_time"] as? String ?? "00:00"
        let colorHex = slot["color_code"] as? String ?? "#0D9488"
        
        return HStack(spacing: 15) {
            // Color indicator
            Circle()
                .fill(Color(hex: colorHex))
                .frame(width: 8, height: 8)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(.system(size: 14, weight: .bold))
                Text("\(startTime) - \(endTime)")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if status == "blocked" {
                Text("BLOCKED")
                    .font(.system(size: 8, weight: .black))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.gray.opacity(0.1))
                    .foregroundColor(.gray)
                    .cornerRadius(6)
            }
            
            HStack(spacing: 12) {
                if status == "available" {
                    Button(action: { updateSlotStatus(slot: slot, action: "block") }) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.orange.opacity(0.7))
                    }
                } else {
                    Button(action: { updateSlotStatus(slot: slot, action: "unblock") }) {
                        Image(systemName: "lock.open.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.teal)
                    }
                }
                
                Button(action: { updateSlotStatus(slot: slot, action: "remove") }) {
                    Image(systemName: "trash.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.red.opacity(0.6))
                }
            }
        }
        .padding(18)
        .background(Color.white.opacity(0.7))
        .cornerRadius(18)
        .padding(.horizontal, 20)
    }

    private func addScheduleSlot() {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateStr = formatter.string(from: selectedDate)
        formatter.dateFormat = "HH:mm:ss"
        let startStr = formatter.string(from: newSlotStart)
        let endStr = formatter.string(from: newSlotEnd)
        
        // Convert color to hex
        let colorStr = selectedSlotColor.toHex() ?? "#0D9488"
        
        let data: [String: Any] = [
            "dentist_id": dentistId,
            "action": "add",
            "date": dateStr,
            "start_time": startStr,
            "end_time": endStr,
            "slot_label": newSlotLabel.isEmpty ? "Operatory Slot" : newSlotLabel,
            "color_code": colorStr
        ]
        
        APIService.manageScheduleSlots(data: data) { result in
            DispatchQueue.main.async {
                if case .success = result {
                    self.toastMessage = "New Slot Allocated"
                    self.showToast = true
                    showAddSlotSheet = false
                    loadSchedule()
                }
            }
        }
    }

    private func updateSlotStatus(slot: [String: Any], action: String) {
        guard let slotID = slot["id"] as? Int else { return }
        
        let data: [String: Any] = [
            "dentist_id": dentistId,
            "action": action,
            "slot_id": slotID
        ]
        
        APIService.manageScheduleSlots(data: data) { result in
            DispatchQueue.main.async {
                if case .success = result {
                    self.toastMessage = "Slot \(action.capitalized)"
                    self.showToast = true
                    loadSchedule()
                }
            }
        }
    }
    private var rescheduleView: some View {
        NavigationView {
            Form {
                Section(header: Text("New Visit Schedule")) {
                    DatePicker("New Date & Time", selection: $newDate)
                    TextField("Reason for rescheduling", text: $rescheduleReason)
                }
                
                Section {
                    Button(action: postponeAppointment) {
                        Text("Confirm Postponement")
                            .frame(maxWidth: .infinity)
                            .bold()
                            .foregroundColor(.white)
                    }
                    .listRowBackground(Color.orange)
                }
            }
            .navigationTitle("Postpone Visit")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { showRescheduleSheet = false }
                }
            }
        }
        .presentationDetents([.medium])
    }
    
    private func statusBadge(_ status: String) -> some View {
        let color: Color = {
            switch status {
            case "scheduled": return .blue
            case "arrived": return .orange
            case "in_progress": return .purple
            case "visited": return .green
            case "not_visited": return .red
            case "postponed": return .orange
            default: return .gray
            }
        }()
        
        let label: String = {
            switch status {
            case "scheduled": return "CONFIRMED"
            case "arrived": return "ARRIVED"
            case "in_progress": return "IN CHAIR"
            case "visited": return "COMPLETED"
            case "not_visited": return "NO SHOW"
            case "postponed": return "POSTPONED"
            default: return status.uppercased()
            }
        }()
        
        return Text(label)
            .font(.system(size: 8, weight: .black))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.1))
            .foregroundColor(color)
            .cornerRadius(6)
    }
    
    private func loadSchedule() {
        isLoading = true
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateStr = formatter.string(from: selectedDate)
        
        APIService.getDentistSchedule(dentistId: dentistId, date: dateStr) { result in
            DispatchQueue.main.async {
                isLoading = false
                if case .success(let response) = result {
                    if let data = response["data"] as? [String: Any] {
                        self.appointments = data["appointments"] as? [[String: Any]] ?? []
                        self.slots = data["slots"] as? [[String: Any]] ?? []
                    }
                }
            }
        }
    }
    
    private func updateStatus(to status: String, for app: [String: Any]? = nil) {
        let targetApp = app ?? selectedAppointment
        guard let appID = targetApp?["id"] as? Int else { return }
        
        let data: [String: Any] = [
            "appointment_id": appID,
            "new_status": status
        ]
        
        APIService.updateVisitStatus(data: data) { result in
            DispatchQueue.main.async {
                if case .success = result {
                    self.toastMessage = "Visit Status: \(status.replacingOccurrences(of: "_", with: " ").uppercased())"
                    self.showToast = true
                }
                loadSchedule()
            }
        }
    }
    
    private func postponeAppointment() {
        guard let appID = selectedAppointment?["id"] as? Int else { return }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateStr = formatter.string(from: newDate)
        formatter.dateFormat = "HH:mm:ss"
        let timeStr = formatter.string(from: newDate)
        
        let data: [String: Any] = [
            "appointment_id": appID,
            "new_status": "postponed",
            "reason": rescheduleReason,
            "new_date": dateStr,
            "new_time": timeStr
        ]
        
        APIService.updateVisitStatus(data: data) { result in
            DispatchQueue.main.async {
                if case .success = result {
                    self.toastMessage = "Postponed & Rescheduled"
                    self.showToast = true
                }
                showRescheduleSheet = false
                loadSchedule()
            }
        }
    }
}
