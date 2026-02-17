import SwiftUI

struct RequestManagementView: View {
    @AppStorage("dentist_id") var storedDentistId: Int = 0
    var dentistId: Int = 0
    
    @State private var requests: [[String: Any]] = []
    @State private var isLoading = false
    @State private var selectedRequest: [String: Any]?
    @State private var showSchedulingSheet = false
    
    private var effectiveDentistId: Int {
        if dentistId != 0 { return dentistId }
        return storedDentistId
    }
    
    // Filtering & Searching
    @State private var searchText = ""
    @State private var selectedFilter = "ALL" // ALL, PENDING, APPROVED, COMPLETED
    
    private var filteredRequests: [[String: Any]] {
        requests.filter { req in
            let name = (req["patient_name"] as? String ?? "").lowercased()
            let status = req["status"] as? String ?? "PENDING"
            
            let matchesSearch = searchText.isEmpty || name.contains(searchText.lowercased())
            let matchesFilter = selectedFilter == "ALL" || status == selectedFilter
            
            return matchesSearch && matchesFilter
        }
    }
    
    // Scheduling parameters
    @State private var selectedDate = Date()
    @State private var selectedDuration = 30
    let durations = [15, 30, 45, 60]
    
    init(dentistId: Int = 0) {
        self.dentistId = dentistId
    }
    
    var body: some View {
        ZStack {
            DentalBackgroundView(animate: true, isDentist: true)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("CONSULTATION REQUESTS")
                            .font(.system(size: 10, weight: .black))
                            .tracking(2)
                            .foregroundColor(.teal)
                        Text("Waitlist Management")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(.dentalDarkBlue)
                    }
                    Spacer()
                    Image(systemName: "bell.badge.fill")
                        .foregroundColor(.teal)
                        .font(.system(size: 20))
                }
                .padding(.horizontal, 25)
                .padding(.top, 20)
                .padding(.bottom, 10)
                
                // Search & Filters
                VStack(spacing: 15) {
                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.teal.opacity(0.6))
                        TextField("Search patients...", text: $searchText)
                            .font(.system(size: 15))
                    }
                    .padding(12)
                    .background(Color.white.opacity(0.8))
                    .cornerRadius(12)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.teal.opacity(0.1), lineWidth: 1))
                    
                    // Filter Chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            FilterChip(title: "ALL", isSelected: selectedFilter == "ALL") { selectedFilter = "ALL" }
                            FilterChip(title: "PENDING", isSelected: selectedFilter == "PENDING") { selectedFilter = "PENDING" }
                            FilterChip(title: "APPROVED", isSelected: selectedFilter == "APPROVED") { selectedFilter = "APPROVED" }
                            FilterChip(title: "COMPLETED", isSelected: selectedFilter == "COMPLETED") { selectedFilter = "COMPLETED" }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 15)
                
                ScrollView {
                    VStack(spacing: 20) {
                        if isLoading {
                            ProgressView()
                                .padding(.top, 100)
                        } else if filteredRequests.isEmpty {
                            VStack(spacing: 15) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 50))
                                    .foregroundColor(.teal.opacity(0.3))
                                Text(searchText.isEmpty ? "No matches for filter" : "No results found")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.secondary)
                            }
                            .padding(.top, 150)
                        } else {
                            ForEach(filteredRequests.indices, id: \.self) { index in
                                let req = filteredRequests[index]
                                let status = req["status"] as? String ?? "PENDING"
                                
                                if status == "APPROVED" || status == "COMPLETED" {
                                    NavigationLink(destination: ConsultationOverviewView(
                                        requestId: req["id"] as? Int ?? 0,
                                        patientId: req["patient_id"] as? Int ?? 0,
                                        dentistId: effectiveDentistId,
                                        patientName: req["patient_name"] as? String ?? "Patient",
                                        dentistName: "Dr. Dentist",
                                        chatId: req["chat_id"] as? Int ?? 0,
                                        role: "DENTIST",
                                        status: status
                                    )) {
                                        requestCard(req: req)
                                    }
                                } else {
                                    requestCard(req: req)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear(perform: loadRequests)
        .sheet(isPresented: $showSchedulingSheet) {
            schedulingSheet
        }
    }
    
    private func requestCard(req: [String: Any]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(req["patient_name"] as? String ?? "Patient")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                    Text("Clinical Consultation")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.secondary)
                }
                Spacer()
                statusBadge(req["status"] as? String ?? "PENDING")
            }
            
            if let msg = req["request_message"] as? String, !msg.isEmpty {
                Text(msg)
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                    .padding(.vertical, 4)
            }
            
            if req["status"] as? String == "PENDING" {
                HStack(spacing: 15) {
                    Button(action: {
                        selectedRequest = req
                        showSchedulingSheet = true
                    }) {
                        Text("Accept Case")
                            .font(.system(size: 12, weight: .black))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.teal)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    
                    Button(action: {
                        respond(requestId: req["id"] as? Int ?? 0, status: "REJECTED")
                    }) {
                        Text("Decline")
                            .font(.system(size: 12, weight: .black))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.red.opacity(0.1))
                            .foregroundColor(.red)
                            .cornerRadius(10)
                    }
                }
            } else if req["status"] as? String == "APPROVED" {
                HStack(spacing: 8) {
                    Label("View Activity Hub", systemImage: "arrow.right.circle.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.teal)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.gray.opacity(0.3))
                }
                .padding(.top, 4)
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.03), radius: 10, x: 0, y: 5)
        .padding(.vertical, 6)
        .padding(.horizontal, 4)
    }
    
    private var schedulingSheet: some View {
        NavigationView {
            Form {
                Section(header: Text("Schedule Appointment")) {
                    DatePicker("Date & Time", selection: $selectedDate)
                    Picker("Duration", selection: $selectedDuration) {
                        ForEach(durations, id: \.self) { dur in
                            Text("\(dur) minutes").tag(dur)
                        }
                    }
                }
                
                Section {
                    Button(action: approveWithSchedule) {
                        Text("Confirm & Approve")
                            .frame(maxWidth: .infinity)
                            .bold()
                            .foregroundColor(.white)
                    }
                    .listRowBackground(Color.green)
                }
            }
            .navigationTitle("New Appointment")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showSchedulingSheet = false }
                }
            }
        }
    }
    
    private func statusBadge(_ status: String) -> some View {
        Text(status)
            .font(.caption2)
            .bold()
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(statusColor(status).opacity(0.1))
            .foregroundColor(statusColor(status))
            .cornerRadius(8)
    }
    
    private func statusColor(_ status: String) -> Color {
        switch status {
        case "PENDING": return .orange
        case "APPROVED": return .green
        case "REJECTED": return .red
        case "COMPLETED": return .blue
        default: return .gray
        }
    }
    
    private func loadRequests() {
        isLoading = true
        APIService.getConsultationRequests(role: "DENTIST", id: effectiveDentistId) { result in
            DispatchQueue.main.async {
                isLoading = false
                if case .success(let data) = result {
                    self.requests = data
                }
            }
        }
    }
    
    private func respond(requestId: Int, status: String) {
        let data: [String: Any] = ["request_id": requestId, "status": status]
        APIService.respondToRequest(data: data) { result in
            DispatchQueue.main.async {
                loadRequests()
            }
        }
    }
    
    private func approveWithSchedule() {
        guard let reqID = selectedRequest?["id"] as? Int else { return }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateStr = formatter.string(from: selectedDate)
        
        formatter.dateFormat = "HH:mm:ss"
        let timeStr = formatter.string(from: selectedDate)
        
        let data: [String: Any] = [
            "request_id": reqID,
            "status": "APPROVED",
            "scheduled_date": dateStr,
            "scheduled_time": timeStr,
            "duration_minutes": selectedDuration
        ]
        
        APIService.respondToRequest(data: data) { result in
            DispatchQueue.main.async {
                showSchedulingSheet = false
                loadRequests()
            }
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11, weight: .black))
                .foregroundColor(isSelected ? .white : .teal)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.teal : Color.teal.opacity(0.1))
                .cornerRadius(20)
        }
    }
}
