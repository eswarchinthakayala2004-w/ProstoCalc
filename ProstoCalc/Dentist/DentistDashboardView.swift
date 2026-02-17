import SwiftUI
import MapKit

struct DentistDashboardView: View {
    @Environment(\.dismiss) var dismiss
    var dentistId: Int
    var onLogout: () -> Void
    
    @State private var dentistData: [String: Any]?
    @State private var isLoading = true
    @State private var showProfile = false
    @State private var showProfileCompletion = false
    @State private var showPricingEditor = false
    @State private var unreadNotificationsCount = 0
    @State private var showNotifications = false
    @State private var selectedTab = 0 // 0: Home, 1: Requests, 2: AI, 3: Schedule, 4: Estimate, 5: Hub
    
    // Streak State
    @State private var currentStreak: Int = 0
    @State private var longestStreak: Int = 0
    @State private var showStreak = false
    
    // Check if professional profile is complete
    private var isProfileComplete: Bool {
        guard let data = dentistData else { return true }
        let spec = data["specialization"] as? String ?? ""
        return !spec.isEmpty
    }
    
    // Robust check for registry completion
    private var isRegistryComplete: Bool {
        guard let data = dentistData, let latVal = data["latitude"] else { return false }
        let latStr = String(describing: latVal)
        if let latDouble = Double(latStr) {
            return latDouble != 0
        }
        return false
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Futuristic Background
            DentalBackgroundView(animate: true, isDentist: true)
                .ignoresSafeArea()
            
            if isLoading {
                VStack(spacing: 20) {
                    ProgressView()
                        .controlSize(.large)
                        .tint(.teal)
                    Text("SYNCHRONIZING CLINICAL NODES...")
                        .font(.system(size: 10, weight: .black))
                        .tracking(2)
                        .foregroundColor(.teal.opacity(0.7))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                NavigationStack {
                    VStack(spacing: 0) {
                        // Content Area based on Selected Tab
                        Group {
                            switch selectedTab {
                            case 0:
                                dashboardHome
                            case 1:
                                RequestManagementView(dentistId: dentistId)
                            case 2:
                                PuterChatView(userId: String(describing: dentistId), role: "dentist", isTabRoot: true, onBack: { selectedTab = 0 })
                            case 3:
                                DentistScheduleView(consultationMode: dentistData?["consultation_mode"] as? String ?? "FULL")
                            case 6:
                                ConsultationCalendarView(role: "DENTIST", userId: dentistId)
                            case 4:
                                DentistCostCalculatorView(selectedTab: $selectedTab)
                            case 5:
                                BriefDetailPage(profileData: dentistData ?? [:], isDentist: true, isTabRoot: true, onBack: { selectedTab = 0 }, onLogout: onLogout) {
                                    fetchDentistDetails()
                                }
                            default:
                                dashboardHome
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .navigationBarHidden(true)
                        
                        // Premium Bottom Menu Bar
                        bottomMenuBar
                    }
                }
            }
        }
        .onAppear { 
            fetchDentistDetails() 
            fetchStreak()
        }
        .onChange(of: isLoading) { newValue in
            if !newValue && !isProfileComplete {
                showProfileCompletion = true
            }
        }
        .fullScreenCover(isPresented: $showProfileCompletion) {
            if let id = Int(String(describing: dentistData?["id"] ?? "\(dentistId)")) {
                DentistProfileCompletionView(dentistId: id, onComplete: {
                    showProfileCompletion = false
                    fetchDentistDetails()
                })
            }
        }
        .sheet(isPresented: $showPricingEditor) {
            TreatmentCostEditorView(dentistId: dentistId)
        }
    }
    
    private var dashboardHome: some View {
        ScrollView {
            VStack(spacing: 25) {
                // Header (Themed)
                HStack {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("CLINICIAN CORE")
                            .font(.system(size: 10, weight: .black))
                            .tracking(1.5)
                            .foregroundColor(.teal)
                        
                        Text("Dr. \(dentistData?["full_name"] as? String ?? "Professional")")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(.dentalDarkBlue)
                    }
                    Spacer()
                    
                    HStack(spacing: 15) {
                        Button(action: { showNotifications = true }) {
                            ZStack {
                                Image(systemName: "bell.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(.teal)
                                    .frame(width: 44, height: 44)
                                    .background(Color.teal.opacity(0.1))
                                    .clipShape(Circle())
                                
                                if unreadNotificationsCount > 0 {
                                    Circle()
                                        .fill(Color.red)
                                        .frame(width: 10, height: 10)
                                        .offset(x: 10, y: -10)
                                }
                            }
                        }
                        
                        Button(action: { selectedTab = 5 }) {
                            ZStack {
                                Circle().fill(LinearGradient(colors: [.teal, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(width: 44, height: 44)
                                Text(String((dentistData?["full_name"] as? String ?? "D").prefix(1)))
                                    .font(.system(size: 18, weight: .black))
                                    .foregroundColor(.white)
                            }
                            .shadow(color: .teal.opacity(0.3), radius: 10, y: 5)
                        }
                    }
                }
                .sheet(isPresented: $showNotifications) {
                    NotificationsView(userId: dentistId, userType: "DENTIST")
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                // Professional Status Card
                VStack(alignment: .leading, spacing: 15) {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle().fill(.white.opacity(0.2)).frame(width: 40, height: 40)
                            Image(systemName: dentistData?["consultation_mode"] as? String == "CALCULATION_ONLY" ? "cpu" : "shield.checkered").foregroundColor(.white)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("PRACTICE STATUS")
                                .font(.system(size: 10, weight: .black))
                                .foregroundColor(.white.opacity(0.7))
                            
                            if dentistData?["consultation_mode"] as? String == "CALCULATION_ONLY" {
                                Text("AI-ONLY ANALYTICS MODE")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                            } else {
                                Text(isRegistryComplete ? "CLINICALLY VERIFIED" : "REGISTRY PENDING")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    Text(dentistData?["consultation_mode"] as? String == "CALCULATION_ONLY" 
                         ? "You are in AI-Analytics mode. Your node is hidden from patients." 
                         : (isRegistryComplete 
                            ? "Your practice at \(dentistData?["clinic_city"] as? String ?? "Assigned Site") is active." 
                            : "Synchronize your clinic footprint to enable neural patient discovery."))
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.9))
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(LinearGradient(colors: [.teal, Color(hex: "0891B2")], startPoint: .topLeading, endPoint: .bottomTrailing))
                .cornerRadius(28)
                .shadow(color: .teal.opacity(0.2), radius: 10, y: 5)
                .padding(.horizontal, 20)
                
                // Quick Statistics
                // Engagement Statistics
                if showStreak {
                    ConsistencyStreakCard(streakCount: currentStreak, longestStreak: longestStreak, isDentist: true)
                        .padding(.horizontal, 20)
                } else {
                    StatCard(title: "Active Clinical Patients", value: "24", icon: "person.2.fill", color: .teal)
                        .padding(.horizontal, 20)
                }
                
                // Patient Hub Quick Actions
                VStack(alignment: .leading, spacing: 15) {
                    Text("Digital Practice Nodes")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.dentalDarkBlue)
                        .padding(.horizontal, 24)
                    
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 18) {
                        Button(action: { selectedTab = 3 }) {
                            DentistNodeItem(icon: "list.bullet.indent", title: "Daily Visits", color: .teal)
                        }
                        Button(action: { selectedTab = 6 }) {
                            DentistNodeItem(icon: "calendar", title: "Calendar", color: .indigo)
                        }
                        Button(action: { showPricingEditor = true }) {
                            DentistNodeItem(icon: "indianrupeesign.circle.fill", title: "Pricing", color: .cyan)
                        }
                        NavigationLink(destination: DentistSettingsView(dentistId: dentistId)) {
                            DentistNodeItem(icon: "gearshape.fill", title: "Settings", color: .blue)
                        }
                        
                        if dentistData?["consultation_mode"] as? String != "CALCULATION_ONLY" {
                            NavigationLink(destination: DentistHabitHistoryListView(dentistId: dentistId)) {
                                DentistNodeItem(icon: "waveform.path.ecg.rectangle.fill", title: "Habit History", color: .purple)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                
                Spacer().frame(height: 100)
            }
        }
    }
    
    private var bottomMenuBar: some View {
        HStack {
            DentistTabItem(icon: "house.fill", title: "Home", isSelected: selectedTab == 0) { selectedTab = 0 }
            
            if dentistData?["consultation_mode"] as? String == "CALCULATION_ONLY" {
                DentistTabItem(icon: "indianrupeesign.circle.fill", title: "Pricing", isSelected: selectedTab == 4) { showPricingEditor = true }
            } else {
                DentistTabItem(icon: "bell.badge.fill", title: "Requests", isSelected: selectedTab == 1) { selectedTab = 1 }
            }
            
            // Central AI Action Button
            Button(action: { selectedTab = 2 }) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [.teal, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 56, height: 56)
                    Image(systemName: "sparkles")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                }
                .shadow(color: .teal.opacity(0.3), radius: 10, y: 5)
                .offset(y: -15)
            }
            
            DentistTabItem(icon: "indianrupeesign.circle.fill", title: "Estimate", isSelected: selectedTab == 4) { selectedTab = 4 }
            DentistTabItem(icon: "square.grid.2x2.fill", title: "Hub", isSelected: selectedTab == 5) { selectedTab = 5 }
        }
        .padding(.horizontal, 10)
        .padding(.top, 10)
        .padding(.bottom, 0)
        .background(
            Color.white
                .shadow(color: Color.black.opacity(0.06), radius: 20, y: -10)
                .ignoresSafeArea()
        )
        .frame(height: 85)
    }
    
    private func fetchDentistDetails() {
        APIService.getDentistDetails(dentistId: dentistId) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let data):
                    self.dentistData = data
                    self.isLoading = false
                    fetchNotifications()
                case .failure(let error):
                    print("DEBUG: Fetch dentist failure: \(error)")
                    self.isLoading = false
                }
            }
        }
    }

    private func fetchNotifications() {
        APIService.getNotifications(userId: dentistId, userType: "DENTIST") { result in
            DispatchQueue.main.async {
                if case .success(let data) = result {
                    self.unreadNotificationsCount = data.filter { $0.is_read == 0 }.count
                }
            }
        }
    }

    private func fetchStreak() {
        APIService.updateConsistencyStreak(userId: dentistId, userType: "DENTIST") { result in
            DispatchQueue.main.async {
                if case .success(let response) = result {
                    if let data = response["data"] as? [String: Any] {
                        self.currentStreak = data["current_streak"] as? Int ?? 0
                        self.longestStreak = data["longest_streak"] as? Int ?? 0
                        self.showStreak = true
                    }
                }
            }
        }
    }
}

struct DentistTabItem: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: isSelected ? .bold : .medium))
                    .foregroundColor(isSelected ? .teal : .gray.opacity(0.5))
                
                Text(title)
                    .font(.system(size: 10, weight: isSelected ? .bold : .medium))
                    .foregroundColor(isSelected ? .teal : .gray.opacity(0.5))
            }
            .frame(maxWidth: .infinity)
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.system(size: 18))
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                
                Text(title)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.gray)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color.white.opacity(0.8))
        .cornerRadius(24)
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white, lineWidth: 1))
        .shadow(color: Color.black.opacity(0.04), radius: 10, y: 5)
    }
}

struct DentistNodeItem: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.08))
                    .frame(width: 56, height: 56)
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(color)
            }
            Text(title.uppercased())
                .font(.system(size: 11, weight: .black))
                .tracking(1)
                .foregroundColor(.dentalDarkBlue)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(Color.white.opacity(0.8))
        .cornerRadius(28)
        .overlay(RoundedRectangle(cornerRadius: 28).stroke(Color.white, lineWidth: 1))
        .shadow(color: .black.opacity(0.02), radius: 10, y: 5)
    }
}

struct RegistryBackground: View {
    let isComplete: Bool
    var body: some View {
        LinearGradient(
            colors: isComplete ? [.dentalDarkBlue, .teal] : [.red.opacity(0.8), .orange.opacity(0.8)],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}
