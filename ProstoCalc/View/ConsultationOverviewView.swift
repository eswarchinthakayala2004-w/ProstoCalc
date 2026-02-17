import SwiftUI

struct ConsultationOverviewView: View {
    let requestId: Int
    let patientId: Int
    let dentistId: Int
    let patientName: String
    let dentistName: String
    let chatId: Int
    let role: String // "DENTIST" or "PATIENT"
    let status: String
    
    @Environment(\.dismiss) var dismiss
    @State private var showPlan = false
    @State private var showTimeline = false
    @State private var showChat = false
    @State private var showNotes = false
    @State private var notes: String = ""
    
    // Plan State
    @State private var existingPlan: [String: Any]? = nil
    @State private var isLoadingPlan = true
    
    // Engagement Analytics State
    @State private var engagement: [String: Any]? = nil
    @State private var isLoadingEngagement = true
    @State private var showHabitAnalyzer = false

    var body: some View {
        ZStack {
            DentalBackgroundView(animate: true, isDentist: role == "DENTIST")
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 25) {
                    // Header Card
                    headerSection
                    

                    
                    // Dashboard Grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                        overviewTile(
                            title: "Chat",
                            subtitle: "Secure Messaging",
                            icon: "bubble.left.and.bubble.right.fill",
                            color: .blue,
                            action: { showChat = true }
                        )
                        
                        overviewTile(
                            title: role == "DENTIST" ? (existingPlan == nil ? "Design Plan" : "Review Plan") : "Treatment Plan",
                            subtitle: existingPlan == nil ? "Initial Options" : "AI Managed Plan",
                            icon: existingPlan == nil ? "pencil.and.outline" : "doc.text.magnifyingglass",
                            color: .indigo,
                            action: { showPlan = true }
                        )
                        
                        overviewTile(
                            title: "History",
                            subtitle: "Clinical Timeline",
                            icon: "clock.badge.checkmark.fill",
                            color: .teal,
                            action: { showTimeline = true }
                        )
                        
                        overviewTile(
                            title: "Clinical Notes",
                            subtitle: "Confidential",
                            icon: "note.text",
                            color: .orange,
                            action: { showNotes = true }
                        )
                        if role == "DENTIST" {
                            overviewTile(
                                title: "Habit Analyzer",
                                subtitle: "AI Risk Engine",
                                icon: "waveform.path.ecg.rectangle.fill",
                                color: .purple,
                                action: { showHabitAnalyzer = true }
                            )
                        }
                        

                    }
                    .padding(.horizontal)
                    
                    // Quick Info Section
                    infoSection
                }
                .padding(.vertical)
            }
        }
        .navigationTitle("Clinical Hub")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .bold))
                }
            }
            ToolbarItem(placement: .principal) {
                Text("ACTIVITY NODE #\(requestId)")
                    .font(.system(size: 10, weight: .black))
                    .tracking(2)
                    .foregroundColor(.secondary)
            }
        }
        .sheet(isPresented: $showChat) {
            SecureChatView(
                chatId: chatId,
                requestId: requestId,
                otherPartyName: role == "DENTIST" ? patientName : dentistName,
                myRole: role
            )
        }
        .fullScreenCover(isPresented: $showPlan) {
            if role == "DENTIST" {
                TreatmentPlanBuilderView(
                    dentistId: dentistId,
                    patientId: patientId,
                    requestId: requestId
                )
            } else {
                if let data = existingPlan {
                    PatientTreatmentPlanView(planData: data)
                } else {
                    noPlanPlaceholder
                }
            }
        }
        .sheet(isPresented: $showTimeline) {
            TreatmentTimelineView(requestId: requestId, isDentist: role == "DENTIST")
        }
        .fullScreenCover(isPresented: $showNotes) {
            PremiumNotesView(requestId: requestId, notes: $notes)
        }
        .sheet(isPresented: $showHabitAnalyzer) {
            NavigationStack {
                HabitImpactAnalyzerView(patientId: patientId, patientName: patientName, dentistId: dentistId)
            }
        }
        .fullScreenCover(isPresented: $showAIProgress) {
            AnalysisHistoryView(history: ExerciseService.shared.aiHistory, isPresented: $showAIProgress)
        }
        .onAppear {
            loadPlanStatus()
            Task {
                await ExerciseService.shared.fetchAIHistory(userId: patientId)
            }
        }
    }
    
    @State private var showAIProgress = false
    
    private var noPlanPlaceholder: some View {
        ZStack {
            DentalBackgroundView(animate: false, isDentist: false).ignoresSafeArea()
            VStack(spacing: 25) {
                ZStack {
                    Circle().fill(Color.indigo.opacity(0.1)).frame(width: 100, height: 100)
                    Image(systemName: "doc.text.magnifyingglass").font(.system(size: 40)).foregroundColor(.indigo)
                }
                Text("No active treatment plan found.")
                    .font(.system(size: 18, weight: .black, design: .rounded))
                Text("Your clinician is currently designing your personalized AI-driven treatment journey.")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                Button("Got it") { showPlan = false }
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.indigo)
                    .padding(.top, 20)
            }
        }
    }
    
    private func loadPlanStatus() {
        self.isLoadingPlan = true
        APIService.getTreatmentPlan(requestId: requestId) { result in
            DispatchQueue.main.async {
                self.isLoadingPlan = false
                if case .success(let data) = result {
                    self.existingPlan = data
                    if let pNotes = data?["clinical_notes"] as? String {
                        self.notes = pNotes
                    }
                }
            }
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 15) {
            ZStack {
                Circle()
                    .fill(Color.teal.opacity(0.1))
                    .frame(width: 80, height: 80)
                
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .frame(width: 60, height: 60)
                    .foregroundColor(.teal)
            }
            
            VStack(spacing: 4) {
                Text(role == "DENTIST" ? patientName : dentistName)
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundColor(.dentalDarkBlue)
                
                Text(role == "DENTIST" ? "Patient Record" : "Healthcare Provider")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.secondary)
            }
            
            VStack(spacing: 12) {
                HStack {
                    let vStatus = existingPlan?["visit_status"] as? String
                    let isRescheduled = existingPlan?["rescheduled_from"] != nil
                    
                    let displayLabel: String = {
                        if let vs = vStatus {
                            switch vs {
                            case "scheduled": return isRescheduled ? "RESCHEDULED" : "ON SCHEDULE"
                            case "arrived": return "PATIENT ARRIVED"
                            case "in_progress": return "IN CHAIR"
                            case "visited": return "VISIT COMPLETED"
                            case "postponed": return "POSTPONED"
                            case "not_visited": return "NO SHOW"
                            case "cancelled": return "CANCELLED"
                            default: return vs.uppercased()
                            }
                        }
                        return status
                    }()
                    
                    let displayColor: Color = {
                        if let vs = vStatus {
                            switch vs {
                            case "scheduled": return isRescheduled ? .indigo : .blue
                            case "arrived": return .blue
                            case "in_progress": return .purple
                            case "visited": return .green
                            case "postponed": return .orange
                            case "not_visited": return .red
                            case "cancelled": return .gray
                            default: return .gray
                            }
                        }
                        return getStatusColor()
                    }()

                    Text(displayLabel)
                        .font(.system(size: 10, weight: .black))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(displayColor.opacity(0.1))
                        .foregroundColor(displayColor)
                        .clipShape(Capsule())
                    
                    Text("ID: #\(requestId)")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.secondary)
                }
                
                if let date = existingPlan?["scheduled_date"] as? String, !date.isEmpty {
                    let vStatus = existingPlan?["visit_status"] as? String
                    let appDetails: (label: String, color: Color) = {
                        let formatter = DateFormatter()
                        formatter.dateFormat = "yyyy-MM-dd"
                        let now = Calendar.current.startOfDay(for: Date())
                        let appDate = formatter.date(from: date) ?? now
                        
                        if vStatus == "visited" {
                            return ("LAST VISIT", .green)
                        } else if vStatus == "postponed" {
                            return ("POSTPONED SLOT", .orange)
                        } else if appDate < now {
                            return ("PAST APPOINTMENT", .secondary)
                        } else if appDate == now {
                            return ("CURRENT APPOINTMENT", .blue)
                        } else {
                            return ("NEXT APPOINTMENT", .blue)
                        }
                    }()
                    
                    HStack(spacing: 12) {
                        Image(systemName: vStatus == "visited" ? "checkmark.seal.fill" : "calendar.badge.clock")
                            .font(.system(size: 14))
                            .foregroundColor(appDetails.color)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(appDetails.label)
                                .font(.system(size: 9, weight: .black))
                                .foregroundColor(.secondary)
                                .tracking(1)
                            
                            Text("\(date.formattedDate()) @ \( (existingPlan?["scheduled_time"] as? String ?? "TBD").formattedTime() )")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundColor(.dentalDarkBlue)
                        }
                    }
                    .padding(.top, 5)
                }
            }
            
            // Professional Postponement Message
            if let originalDate = existingPlan?["original_date"] as? String {
                VStack(spacing: 12) {
                    Divider().background(Color.orange.opacity(0.1))
                    
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            Image(systemName: "clock.arrow.2.circlepath")
                                .font(.system(size: 12))
                            Text("SCHEDULE ADJUSTMENT")
                                .font(.system(size: 10, weight: .black))
                                .tracking(1)
                        }
                        .foregroundColor(.orange)
                        
                        Text("This visit was postponed from its original slot on \(originalDate.formattedDate()).")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.secondary)
                        
                        if let reason = existingPlan?["postpone_reason"] as? String, !reason.isEmpty {
                            Text(reason)
                                .font(.system(size: 10, weight: .bold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Color.orange.opacity(0.08))
                                .foregroundColor(.orange)
                                .cornerRadius(6)
                                .padding(.top, 2)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.top, 10)
            }
        }
        .padding(30)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.7))
        .cornerRadius(30)
        .shadow(color: .black.opacity(0.05), radius: 20, x: 0, y: 10)
        .padding(.horizontal)
    }
    
    private func overviewTile(title: String, subtitle: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 15) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.1))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: icon)
                        .foregroundColor(color)
                        .font(.system(size: 18, weight: .bold))
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.secondary)
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white)
            .cornerRadius(24)
            .shadow(color: color.opacity(0.1), radius: 10, x: 0, y: 5)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("QUICK STATS")
                .font(.system(size: 10, weight: .black))
                .tracking(1)
                .foregroundColor(.secondary)
            
            let items = existingPlan?["items"] as? [[String: Any]] ?? []
            let totalCost: Double = items.reduce(0.0) { acc, item in 
                let costStr = String(describing: item["cost"] ?? "0")
                return acc + (Double(costStr) ?? 0.0)
            }
            let totalSessions: Int = items.count > 0 ? items.count : 0
            
            HStack(spacing: 20) {
                StatViewItem(label: "Sessions", value: "\(totalSessions)", color: .teal)
                StatViewItem(label: "Est. Total", value: "₹\(Int(totalCost))", color: .indigo)
                StatViewItem(label: "Risk", value: totalCost > 10000 ? "Moderate" : "Low", color: totalCost > 10000 ? .orange : .green)
            }
        }
        .padding(25)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.5))
        .cornerRadius(24)
        .padding(.horizontal)
    }
    
    private func getStatusColor() -> Color {
        switch status.uppercased() {
        case "APPROVED": return .green
        case "PENDING": return .orange
        case "REJECTED": return .red
        default: return .gray
        }
    }
    /* fetchEngagement() removed - streak no longer shown in overview */
}

struct StatViewItem: View {
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.system(size: 16, weight: .black, design: .rounded))
                .foregroundColor(.primary)
            Text(label)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.secondary)
        }
    }
}

