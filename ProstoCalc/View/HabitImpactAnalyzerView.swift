import SwiftUI

// MARK: - Dentist Habit Impact Analyzer View
struct HabitImpactAnalyzerView: View {
    let patientId: Int
    let patientName: String
    let dentistId: Int
    
    @Environment(\.dismiss) var dismiss
    
    // Habit Inputs
    @State private var tobaccoPerDay: String = ""
    @State private var tobaccoYears: String = ""
    @State private var arecaPerDay: String = ""
    @State private var arecaYears: String = ""
    @State private var alcohol: Bool = false
    
    // Clinical Data
    @State private var mouthOpeningMM: String = ""
    @State private var currentGrade: String = "Grade I"
    let gradeOptions = ["Grade I", "Grade II", "Grade III", "Grade IV"]
    
    // Results
    @State private var riskMultiplier: Double = 0
    @State private var fibrosisRiskPercent: Double = 0
    @State private var counselingLevel: String = ""
    @State private var simulations: [[String: Any]] = []
    @State private var hasResult = false
    @State private var isAnalyzing = false
    
    // History
    @State private var showHistory = false
    
    var body: some View {
        ZStack {
            DentalBackgroundView(animate: true, isDentist: true)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 25) {
                    // Header
                    headerSection
                    
                    // Habit Input Section
                    habitInputSection
                    
                    // Clinical Data Section
                    clinicalDataSection
                    
                    // Analyze Button
                    analyzeButton
                    
                    // Results Section
                    if hasResult {
                        resultSection
                        graphSection
                        disclaimerSection
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Habit Impact Analyzer")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .bold))
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showHistory.toggle() }) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.indigo)
                }
            }
        }
        .sheet(isPresented: $showHistory) {
            HabitRiskHistoryView(patientId: patientId, patientName: patientName, dentistId: dentistId)
        }
    }
    
    // MARK: - Header
    private var headerSection: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [Color(hex: "7C3AED"), Color(hex: "4F46E5")], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 70, height: 70)
                    .shadow(color: Color(hex: "7C3AED").opacity(0.4), radius: 15, y: 8)
                
                Image(systemName: "waveform.path.ecg.rectangle.fill")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
            }
            
            Text("AI HABIT IMPACT ANALYZER")
                .font(.system(size: 10, weight: .black))
                .tracking(3)
                .foregroundColor(.secondary)
            
            Text(patientName)
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundColor(.dentalDarkBlue)
            
            Text("OSMF Risk Profiling Engine")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.secondary)
        }
        .padding(30)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.8))
        .cornerRadius(30)
        .shadow(color: .black.opacity(0.04), radius: 15, y: 8)
    }
    
    // MARK: - Habit Input
    private var habitInputSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            HabitSectionHeader(title: "HABIT PROFILE", icon: "flame.fill", color: .orange)
            
            HStack(spacing: 15) {
                HabitInputField(label: "Tobacco/Day", text: $tobaccoPerDay, icon: "smoke.fill", color: .red)
                HabitInputField(label: "Tobacco Years", text: $tobaccoYears, icon: "calendar", color: .red)
            }
            
            HStack(spacing: 15) {
                HabitInputField(label: "Areca/Day", text: $arecaPerDay, icon: "leaf.fill", color: .green)
                HabitInputField(label: "Areca Years", text: $arecaYears, icon: "calendar", color: .green)
            }
            
            // Alcohol Toggle
            HStack {
                HStack(spacing: 10) {
                    Image(systemName: "drop.fill")
                        .foregroundColor(.purple)
                        .font(.system(size: 16))
                    
                    Text("Alcohol Consumption")
                        .font(.system(size: 14, weight: .bold))
                }
                
                Spacer()
                
                Toggle("", isOn: $alcohol)
                    .tint(.purple)
            }
            .padding(16)
            .background(Color.purple.opacity(0.05))
            .cornerRadius(16)
        }
        .padding(25)
        .background(Color.white.opacity(0.8))
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.04), radius: 12, y: 6)
    }
    
    // MARK: - Clinical Data
    private var clinicalDataSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            HabitSectionHeader(title: "CLINICAL DATA", icon: "stethoscope", color: .teal)
            
            HStack(spacing: 15) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Mouth Opening (mm)")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.secondary)
                    
                    TextField("e.g. 22", text: $mouthOpeningMM)
                        .keyboardType(.decimalPad)
                        .padding(14)
                        .background(Color.teal.opacity(0.06))
                        .cornerRadius(14)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.teal.opacity(0.2), lineWidth: 1)
                        )
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("OSMF Grade")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.secondary)
                    
                    Picker("Grade", selection: $currentGrade) {
                        ForEach(gradeOptions, id: \.self) { grade in
                            Text(grade).tag(grade)
                        }
                    }
                    .pickerStyle(.menu)
                    .padding(10)
                    .background(Color.teal.opacity(0.06))
                    .cornerRadius(14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.teal.opacity(0.2), lineWidth: 1)
                    )
                }
            }
        }
        .padding(25)
        .background(Color.white.opacity(0.8))
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.04), radius: 12, y: 6)
    }
    
    // MARK: - Analyze Button
    private var analyzeButton: some View {
        Button(action: performAnalysis) {
            HStack(spacing: 12) {
                if isAnalyzing {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: "brain.head.profile.fill")
                        .font(.system(size: 18, weight: .bold))
                }
                
                Text(isAnalyzing ? "COMPUTING RISK..." : "ANALYZE FIBROSIS RISK")
                    .font(.system(size: 14, weight: .black))
                    .tracking(1)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(18)
            .background(
                LinearGradient(colors: [Color(hex: "7C3AED"), Color(hex: "4F46E5")],
                              startPoint: .leading, endPoint: .trailing)
            )
            .cornerRadius(20)
            .shadow(color: Color(hex: "7C3AED").opacity(0.3), radius: 15, y: 8)
        }
        .disabled(isAnalyzing)
    }
    
    // MARK: - Results
    private var resultSection: some View {
        VStack(spacing: 20) {
            HabitSectionHeader(title: "ANALYSIS RESULTS", icon: "chart.bar.doc.horizontal.fill", color: Color(hex: "7C3AED"))
            
            HStack(spacing: 15) {
                ResultMetricCard(
                    title: "RISK MULTIPLIER",
                    value: "\(String(format: "%.1f", riskMultiplier))x",
                    color: riskMultiplier > 3.0 ? .red : riskMultiplier > 2.0 ? .orange : .green,
                    icon: "arrow.up.right"
                )
                
                ResultMetricCard(
                    title: "FIBROSIS RISK",
                    value: "\(Int(fibrosisRiskPercent))%",
                    color: fibrosisRiskPercent > 65 ? .red : fibrosisRiskPercent > 40 ? .orange : .green,
                    icon: "chart.line.uptrend.xyaxis"
                )
            }
            
            // Counseling Level Banner
            HStack(spacing: 12) {
                Image(systemName: counselingIcon)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                
                VStack(alignment: .leading, spacing: 3) {
                    Text("COUNSELING INTENSITY")
                        .font(.system(size: 8, weight: .black))
                        .tracking(1)
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text(counselingLevel)
                        .font(.system(size: 20, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.white.opacity(0.6))
            }
            .padding(20)
            .background(
                LinearGradient(colors: counselingGradientColors,
                              startPoint: .leading, endPoint: .trailing)
            )
            .cornerRadius(20)
            .shadow(color: counselingGradientColors[0].opacity(0.3), radius: 12, y: 6)
        }
        .padding(25)
        .background(Color.white.opacity(0.8))
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.06), radius: 15, y: 8)
    }
    
    // MARK: - Graph Section
    private var graphSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            HabitSectionHeader(title: "REDUCTION SIMULATION", icon: "chart.xyaxis.line", color: .teal)
            
            Text("Projected fibrosis risk at different habit usage levels")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.secondary)
            
            // Bar Chart
            VStack(spacing: 14) {
                ForEach(simulations.indices, id: \.self) { index in
                    let sim = simulations[index]
                    let label = sim["label"] as? String ?? ""
                    let risk = sim["fibrosis_risk_percent"] as? Double ?? 0
                    let tobacco = sim["tobacco_per_day"] as? Int ?? 0
                    let areca = sim["areca_per_day"] as? Int ?? 0
                    let counseling = sim["counseling_level"] as? String ?? ""
                    
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(label)
                                .font(.system(size: 11, weight: .black))
                                .foregroundColor(.primary)
                                .frame(width: 70, alignment: .leading)
                            
                            Text("T:\(tobacco) A:\(areca)")
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                .foregroundColor(.secondary)
                            
                            Spacer()
                            
                            Text("\(Int(risk))%")
                                .font(.system(size: 13, weight: .black, design: .rounded))
                                .foregroundColor(barColor(for: risk))
                        }
                        
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color.gray.opacity(0.1))
                                    .frame(height: 10)
                                
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(
                                        LinearGradient(
                                            colors: [barColor(for: risk), barColor(for: risk).opacity(0.6)],
                                            startPoint: .leading, endPoint: .trailing
                                        )
                                    )
                                    .frame(width: geo.size.width * CGFloat(risk / 100.0), height: 10)
                                    .animation(.easeInOut(duration: 0.8).delay(Double(index) * 0.15), value: hasResult)
                            }
                        }
                        .frame(height: 10)
                    }
                }
            }
            
            // Legend
            HStack(spacing: 15) {
                LegendDot(color: .green, text: "Low Risk")
                LegendDot(color: .orange, text: "Moderate")
                LegendDot(color: .red, text: "Intensive")
            }
            .padding(.top, 8)
        }
        .padding(25)
        .background(Color.white.opacity(0.8))
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.04), radius: 12, y: 6)
    }
    
    // MARK: - Disclaimer
    private var disclaimerSection: some View {
        HStack(spacing: 10) {
            Image(systemName: "info.circle.fill")
                .font(.system(size: 14))
                .foregroundColor(.indigo.opacity(0.5))
            
            Text("AI analysis is supportive and not a substitute for clinical judgment.")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.secondary)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.indigo.opacity(0.04))
        .cornerRadius(16)
    }
    
    // MARK: - Logic
    private func performAnalysis() {
        isAnalyzing = true
        
        let data: [String: Any] = [
            "patient_id": patientId,
            "dentist_id": dentistId,
            "tobacco_per_day": Int(tobaccoPerDay) ?? 0,
            "tobacco_years": Int(tobaccoYears) ?? 0,
            "areca_per_day": Int(arecaPerDay) ?? 0,
            "areca_years": Int(arecaYears) ?? 0,
            "alcohol": alcohol,
            "mouth_opening_mm": Double(mouthOpeningMM) ?? 0,
            "current_grade": currentGrade
        ]
        
        APIService.analyzeHabitRisk(data: data) { result in
            DispatchQueue.main.async {
                self.isAnalyzing = false
                
                switch result {
                case .success(let resData):
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                        self.riskMultiplier = resData["risk_multiplier"] as? Double ?? 0
                        self.fibrosisRiskPercent = resData["fibrosis_risk_percent"] as? Double ?? 0
                        self.counselingLevel = resData["counseling_level"] as? String ?? "Unknown"
                        self.simulations = resData["simulations"] as? [[String: Any]] ?? []
                        self.hasResult = true
                    }
                    
                case .failure(let error):
                    print("Habit analysis error: \(error)")
                }
            }
        }
    }
    
    private var counselingIcon: String {
        switch counselingLevel {
        case "Intensive": return "exclamationmark.triangle.fill"
        case "Moderate": return "exclamationmark.circle.fill"
        default: return "checkmark.circle.fill"
        }
    }
    
    private var counselingGradientColors: [Color] {
        switch counselingLevel {
        case "Intensive": return [.red, Color(hex: "DC2626")]
        case "Moderate": return [.orange, Color(hex: "EA580C")]
        default: return [.green, Color(hex: "16A34A")]
        }
    }
    
    private func barColor(for risk: Double) -> Color {
        if risk > 65 { return .red }
        if risk > 40 { return .orange }
        return .green
    }
}

// MARK: - Supporting Views

struct HabitSectionHeader: View {
    let title: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(color)
            
            Text(title)
                .font(.system(size: 10, weight: .black))
                .tracking(2)
                .foregroundColor(.secondary)
        }
    }
}

struct HabitInputField: View {
    let label: String
    @Binding var text: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 10))
                    .foregroundColor(color)
                Text(label)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.secondary)
            }
            
            TextField("0", text: $text)
                .keyboardType(.numberPad)
                .padding(14)
                .background(color.opacity(0.05))
                .cornerRadius(14)
                .font(.system(size: 18, weight: .black, design: .rounded))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(color.opacity(0.15), lineWidth: 1)
                )
        }
    }
}

struct ResultMetricCard: View {
    let title: String
    let value: String
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(color)
                Spacer()
            }
            
            Text(title)
                .font(.system(size: 8, weight: .black))
                .tracking(1)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundColor(color)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.06))
        .cornerRadius(18)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(color.opacity(0.15), lineWidth: 1)
        )
    }
}

struct LegendDot: View {
    let color: Color
    let text: String
    
    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(text)
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - History View (Loads its own data from API)
struct HabitRiskHistoryView: View {
    let patientId: Int
    let patientName: String
    let dentistId: Int
    @Environment(\.dismiss) var dismiss
    
    @State private var history: [[String: Any]] = []
    @State private var isLoading = true
    
    var body: some View {
        NavigationStack {
            ZStack {
                DentalBackgroundView(animate: false, isDentist: true)
                    .ignoresSafeArea()
                
                if isLoading {
                    VStack(spacing: 20) {
                        ProgressView()
                            .scaleEffect(1.2)
                        Text("Loading history...")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.secondary)
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 15) {
                            if history.isEmpty {
                                VStack(spacing: 20) {
                                    Image(systemName: "chart.bar.xaxis.ascending")
                                        .font(.system(size: 50))
                                        .foregroundColor(.secondary.opacity(0.3))
                                    
                                    Text("No analysis history available.")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(.secondary)
                                }
                                .padding(.top, 100)
                            } else {
                                ForEach(history.indices, id: \.self) { index in
                                    let record = history[index]
                                    NavigationLink(destination: HabitRiskDetailView(record: record, patientName: patientName)) {
                                        HistoryRecordCard(record: record)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Risk History: \(patientName)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { dismiss() }
                        .font(.system(size: 16, weight: .bold))
                }
            }
        }
        .onAppear(perform: loadHistory)
    }
    
    private func loadHistory() {
        isLoading = true
        APIService.getHabitRiskHistory(patientId: patientId, dentistId: dentistId) { result in
            DispatchQueue.main.async {
                self.isLoading = false
                if case .success(let data) = result {
                    self.history = data
                }
            }
        }
    }
}

// MARK: - Detailed View for a single analysis record
struct HabitRiskDetailView: View {
    let record: [String: Any]
    let patientName: String
    
    private var riskPercent: Double {
        record["fibrosis_risk_percent"] as? Double ?? 0
    }
    
    private var riskMultiplier: Double {
        record["calculated_risk_multiplier"] as? Double ?? 0
    }
    
    private var counselingLevel: String {
        record["counseling_level"] as? String ?? "Unknown"
    }
    
    private var tobaccoPerDay: Int {
        if let v = record["tobacco_per_day"] as? Int { return v }
        if let s = record["tobacco_per_day"] as? String, let v = Int(s) { return v }
        return 0
    }
    
    private var tobaccoYears: Int {
        if let v = record["tobacco_years"] as? Int { return v }
        if let s = record["tobacco_years"] as? String, let v = Int(s) { return v }
        return 0
    }
    
    private var arecaPerDay: Int {
        if let v = record["areca_per_day"] as? Int { return v }
        if let s = record["areca_per_day"] as? String, let v = Int(s) { return v }
        return 0
    }
    
    private var arecaYears: Int {
        if let v = record["areca_years"] as? Int { return v }
        if let s = record["areca_years"] as? String, let v = Int(s) { return v }
        return 0
    }
    
    private var alcoholUsed: Bool {
        if let v = record["alcohol"] as? Bool { return v }
        if let v = record["alcohol"] as? Int { return v == 1 }
        if let s = record["alcohol"] as? String { return s == "1" || s == "true" }
        return false
    }
    
    private var mouthOpening: Double {
        if let v = record["mouth_opening_mm"] as? Double { return v }
        if let s = record["mouth_opening_mm"] as? String, let v = Double(s) { return v }
        return 0
    }
    
    private var currentGrade: String {
        record["current_grade"] as? String ?? "N/A"
    }
    
    private var createdAt: String {
        "\(record["created_at"] ?? "")"
    }
    
    private var riskColor: Color {
        if riskPercent > 65 { return .red }
        if riskPercent > 40 { return .orange }
        return .green
    }
    
    private var counselingGradientColors: [Color] {
        switch counselingLevel {
        case "Intensive": return [.red, Color(hex: "DC2626")]
        case "Moderate": return [.orange, Color(hex: "EA580C")]
        default: return [.green, Color(hex: "16A34A")]
        }
    }
    
    private var counselingIcon: String {
        switch counselingLevel {
        case "Intensive": return "exclamationmark.triangle.fill"
        case "Moderate": return "exclamationmark.circle.fill"
        default: return "checkmark.circle.fill"
        }
    }
    
    var body: some View {
        ZStack {
            DentalBackgroundView(animate: false, isDentist: true)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(LinearGradient(colors: [Color(hex: "7C3AED"), Color(hex: "4F46E5")], startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 60, height: 60)
                                .shadow(color: Color(hex: "7C3AED").opacity(0.3), radius: 12, y: 6)
                            
                            Image(systemName: "doc.text.magnifyingglass")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        Text("ANALYSIS DETAIL")
                            .font(.system(size: 10, weight: .black))
                            .tracking(3)
                            .foregroundColor(.secondary)
                        
                        Text(patientName)
                            .font(.system(size: 20, weight: .black, design: .rounded))
                            .foregroundColor(.dentalDarkBlue)
                        
                        if !createdAt.isEmpty {
                            Text(createdAt.formattedDateTime())
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(25)
                    .frame(maxWidth: .infinity)
                    .background(Color.white.opacity(0.8))
                    .cornerRadius(24)
                    
                    // Risk Metrics
                    HStack(spacing: 15) {
                        ResultMetricCard(
                            title: "RISK MULTIPLIER",
                            value: "\(String(format: "%.1f", riskMultiplier))x",
                            color: riskMultiplier > 3.0 ? .red : riskMultiplier > 2.0 ? .orange : .green,
                            icon: "arrow.up.right"
                        )
                        
                        ResultMetricCard(
                            title: "FIBROSIS RISK",
                            value: "\(Int(riskPercent))%",
                            color: riskColor,
                            icon: "chart.line.uptrend.xyaxis"
                        )
                    }
                    
                    // Counseling Level Banner
                    HStack(spacing: 12) {
                        Image(systemName: counselingIcon)
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                        
                        VStack(alignment: .leading, spacing: 3) {
                            Text("COUNSELING INTENSITY")
                                .font(.system(size: 8, weight: .black))
                                .tracking(1)
                                .foregroundColor(.white.opacity(0.8))
                            
                            Text(counselingLevel)
                                .font(.system(size: 20, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "checkmark.shield.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .padding(20)
                    .background(
                        LinearGradient(colors: counselingGradientColors,
                                      startPoint: .leading, endPoint: .trailing)
                    )
                    .cornerRadius(20)
                    .shadow(color: counselingGradientColors[0].opacity(0.3), radius: 12, y: 6)
                    
                    // Habit Profile Details
                    VStack(alignment: .leading, spacing: 18) {
                        HabitSectionHeader(title: "HABIT PROFILE", icon: "flame.fill", color: .orange)
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                            DetailStatCard(label: "Tobacco/Day", value: "\(tobaccoPerDay)", icon: "smoke.fill", color: .red)
                            DetailStatCard(label: "Tobacco Years", value: "\(tobaccoYears)", icon: "calendar", color: .red)
                            DetailStatCard(label: "Areca/Day", value: "\(arecaPerDay)", icon: "leaf.fill", color: .green)
                            DetailStatCard(label: "Areca Years", value: "\(arecaYears)", icon: "calendar", color: .green)
                        }
                        
                        // Alcohol
                        HStack(spacing: 10) {
                            Image(systemName: "drop.fill")
                                .foregroundColor(.purple)
                                .font(.system(size: 14))
                            Text("Alcohol")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(alcoholUsed ? "Yes" : "No")
                                .font(.system(size: 14, weight: .black))
                                .foregroundColor(alcoholUsed ? .red : .green)
                        }
                        .padding(14)
                        .background(Color.purple.opacity(0.05))
                        .cornerRadius(14)
                    }
                    .padding(25)
                    .background(Color.white.opacity(0.8))
                    .cornerRadius(24)
                    .shadow(color: .black.opacity(0.04), radius: 12, y: 6)
                    
                    // Clinical Data Details
                    VStack(alignment: .leading, spacing: 18) {
                        HabitSectionHeader(title: "CLINICAL DATA", icon: "stethoscope", color: .teal)
                        
                        HStack(spacing: 15) {
                            DetailStatCard(label: "Mouth Opening", value: "\(String(format: "%.1f", mouthOpening)) mm", icon: "ruler", color: .teal)
                            DetailStatCard(label: "OSMF Grade", value: currentGrade, icon: "chart.bar.fill", color: .teal)
                        }
                    }
                    .padding(25)
                    .background(Color.white.opacity(0.8))
                    .cornerRadius(24)
                    .shadow(color: .black.opacity(0.04), radius: 12, y: 6)
                    
                    // Disclaimer
                    HStack(spacing: 10) {
                        Image(systemName: "info.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.indigo.opacity(0.5))
                        
                        Text("AI analysis is supportive and not a substitute for clinical judgment.")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.secondary)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.indigo.opacity(0.04))
                    .cornerRadius(16)
                }
                .padding()
            }
        }
        .navigationTitle("Analysis Detail")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Detail Stat Card
struct DetailStatCard: View {
    let label: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 18, weight: .black, design: .rounded))
                .foregroundColor(.primary)
            
            Text(label)
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(color.opacity(0.06))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(color.opacity(0.12), lineWidth: 1)
        )
    }
}

struct HistoryRecordCard: View {
    let record: [String: Any]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("RISK: \(Int(record["fibrosis_risk_percent"] as? Double ?? 0))%")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundColor(riskColor)
                    
                    let dateStr = "\(record["created_at"] ?? "")"
                    Text(dateStr.formattedDateTime())
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                HStack(spacing: 8) {
                    Text(record["counseling_level"] as? String ?? "")
                        .font(.system(size: 10, weight: .black))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(riskColor.opacity(0.1))
                        .foregroundColor(riskColor)
                        .clipShape(Capsule())
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.secondary.opacity(0.4))
                }
            }
            
            HStack(spacing: 20) {
                HabitStat(label: "Tobacco", value: "\(record["tobacco_per_day"] as? Int ?? 0)/day", icon: "smoke.fill")
                HabitStat(label: "Areca", value: "\(record["areca_per_day"] as? Int ?? 0)/day", icon: "leaf.fill")
                HabitStat(label: "Multiplier", value: "\(String(format: "%.1f", record["calculated_risk_multiplier"] as? Double ?? 0))x", icon: "arrow.up.right")
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.04), radius: 10, y: 5)
    }
    
    private var riskColor: Color {
        let risk = record["fibrosis_risk_percent"] as? Double ?? 0
        if risk > 65 { return .red }
        if risk > 40 { return .orange }
        return .green
    }
}

struct HabitStat: View {
    let label: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
            Text(value)
                .font(.system(size: 12, weight: .black, design: .rounded))
            Text(label)
                .font(.system(size: 8, weight: .bold))
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Dentist Habit Analysis History List (for Dashboard)
struct DentistHabitHistoryListView: View {
    let dentistId: Int
    @Environment(\.dismiss) var dismiss
    
    @State private var patients: [[String: Any]] = []
    @State private var isLoading = true
    @State private var allHistory: [[String: Any]] = []
    
    var body: some View {
        ZStack {
            DentalBackgroundView(animate: true, isDentist: true)
                .ignoresSafeArea()
            
            if isLoading {
                VStack(spacing: 20) {
                    ProgressView()
                        .scaleEffect(1.2)
                    Text("Loading analyses...")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.secondary)
                }
            } else if allHistory.isEmpty {
                VStack(spacing: 20) {
                    ZStack {
                        Circle()
                            .fill(Color.purple.opacity(0.1))
                            .frame(width: 90, height: 90)
                        Image(systemName: "waveform.path.ecg.rectangle.fill")
                            .font(.system(size: 36))
                            .foregroundColor(.purple)
                    }
                    
                    Text("No Habit Analyses Yet")
                        .font(.system(size: 20, weight: .black, design: .rounded))
                        .foregroundColor(.dentalDarkBlue)
                    
                    Text("Habit risk analyses will appear here once you perform them from a patient's consultation overview.")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
            } else {
                ScrollView {
                    VStack(spacing: 15) {
                        // Header
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(LinearGradient(colors: [Color(hex: "7C3AED"), Color(hex: "4F46E5")], startPoint: .topLeading, endPoint: .bottomTrailing))
                                    .frame(width: 60, height: 60)
                                    .shadow(color: Color(hex: "7C3AED").opacity(0.3), radius: 12, y: 6)
                                
                                Image(systemName: "waveform.path.ecg.rectangle.fill")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            
                            Text("HABIT ANALYSIS HISTORY")
                                .font(.system(size: 10, weight: .black))
                                .tracking(3)
                                .foregroundColor(.secondary)
                            
                            Text("\(allHistory.count) Analyses")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.dentalDarkBlue)
                        }
                        .padding(25)
                        .frame(maxWidth: .infinity)
                        .background(Color.white.opacity(0.8))
                        .cornerRadius(24)
                        
                        // Group by patient
                        ForEach(groupedByPatient.keys.sorted(), id: \.self) { patientId in
                            if let records = groupedByPatient[patientId], !records.isEmpty {
                                let patientName = records.first?["patient_name"] as? String ?? "Patient #\(patientId)"
                                
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        ZStack {
                                            Circle()
                                                .fill(Color.purple.opacity(0.1))
                                                .frame(width: 36, height: 36)
                                            Text(String(patientName.prefix(1)))
                                                .font(.system(size: 14, weight: .black))
                                                .foregroundColor(.purple)
                                        }
                                        
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(patientName)
                                                .font(.system(size: 16, weight: .black, design: .rounded))
                                                .foregroundColor(.dentalDarkBlue)
                                            Text("\(records.count) analyses")
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    .padding(.horizontal, 5)
                                    
                                    ForEach(records.indices, id: \.self) { idx in
                                        let record = records[idx]
                                        NavigationLink(destination: HabitRiskDetailView(record: record, patientName: patientName)) {
                                            HistoryRecordCard(record: record)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                                .padding(20)
                                .background(Color.white.opacity(0.6))
                                .cornerRadius(24)
                            }
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Habit Analyses")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .bold))
                }
            }
        }
        .onAppear(perform: loadAllAnalyses)
    }
    
    private var groupedByPatient: [Int: [[String: Any]]] {
        var groups: [Int: [[String: Any]]] = [:]
        for record in allHistory {
            let pid: Int
            if let v = record["patient_id"] as? Int {
                pid = v
            } else if let s = record["patient_id"] as? String, let v = Int(s) {
                pid = v
            } else {
                continue
            }
            groups[pid, default: []].append(record)
        }
        return groups
    }
    
    private func loadAllAnalyses() {
        isLoading = true
        APIService.getAllHabitRiskHistory(dentistId: dentistId) { result in
            DispatchQueue.main.async {
                self.isLoading = false
                if case .success(let data) = result {
                    self.allHistory = data
                }
            }
        }
    }
}
