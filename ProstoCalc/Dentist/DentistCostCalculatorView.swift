import SwiftUI

struct DentistCostCalculatorView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var nanobot = NanobotService.shared
    @Binding var selectedTab: Int
    @AppStorage("dentist_id") var dentistId: Int = 1 
    @State private var patientIdInput: String = "" 
    
    // Inputs
    @State private var treatmentType = "Crown"
    @State private var teethCount = 1
    @State private var sessions = 1
    @State private var complexity: CoreMLCostEstimator.TreatmentComplexity = .medium
    @State private var material: CoreMLCostEstimator.MaterialType = .standard
    
    // Data & State
    @State private var pricelist: [String: Double] = [:]
    @State private var estimation: CoreMLCostEstimator.EstimationResult?
    @State private var aiExplanation = ""
    @State private var isCalculating = false
    @State private var isSaving = false
    @State private var isSaved = false
    @State private var showSavedAlert = false
    @State private var isLoadingPricing = true
    
    // Premium Analytics Inputs
    @State private var patientAge = 35
    @State private var hygieneRating = 7 // 1-10
    @State private var urgencyRating = 5 // 1-10
    @State private var premiumResult: PremiumAnalysisResult?
    
    @State private var treatments = ["Extraction", "Crown", "Implant", "CD", "RPD", "RCT", "FMR"] // Default fallback
    
    var body: some View {
        ZStack {
            DentalBackgroundView(animate: true, isDentist: true)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Spacer()
                    Text("CLINICAL COST ESTIMATOR")
                        .font(.system(size: 14, weight: .black))
                        .tracking(2)
                        .foregroundColor(.teal)
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 10)
                .padding(.bottom, 20)
                
                if isLoadingPricing {
                    VStack {
                        ProgressView().tint(.white)
                        Text("Syncing Clinic Pricing...").font(.caption).foregroundColor(.white).padding(.top, 10)
                    }
                    .frame(maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(spacing: 25) {
                            // 1. Estimation Display
                            VStack(spacing: 15) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("PROJECTED CLINICAL VALUE")
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundColor(.white.opacity(0.8))
                                        if let est = estimation {
                                            Text("₹\(est.baseCost, specifier: "%.0f")")
                                                .font(.system(size: 40, weight: .black, design: .rounded))
                                                .foregroundColor(.white)
                                                .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                                        } else {
                                            Text("₹--")
                                                .font(.system(size: 40, weight: .black, design: .rounded))
                                                .foregroundColor(.white.opacity(0.5))
                                        }
                                    }
                                    Spacer()
                                    if let est = estimation {
                                        VStack(alignment: .trailing, spacing: 4) {
                                            Text("VARIANCE RANGE")
                                                .font(.system(size: 9, weight: .bold))
                                                .foregroundColor(.white.opacity(0.8))
                                            Text("₹\(est.minRange, specifier: "%.0f") - ₹\(est.maxRange, specifier: "%.0f")")
                                                .font(.system(size: 14, weight: .bold))
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 10)
                                                .padding(.vertical, 4)
                                                .background(Color.white.opacity(0.15))
                                                .cornerRadius(8)
                                        }
                                    }
                                }
                                
                                    Divider().background(Color.white.opacity(0.3))
                                
                                HStack {
                                    if let rate = pricelist[treatmentType] {
                                        Label("Clinic Rate: ₹\(rate, specifier: "%.0f")", systemImage: "building.2.fill")
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundColor(.teal)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Color.white)
                                            .cornerRadius(4)
                                    } else {
                                        Label("Core ML Default Rate", systemImage: "cpu.fill")
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundColor(.white.opacity(0.9))
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Color.clear)
                                            .cornerRadius(4)
                                    }
                                    
                                    Spacer()
                                    if let est = estimation {
                                        Text("Confidence: \(Int(est.confidenceScore * 100))%")
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundColor(.white.opacity(0.9))
                                    }
                                }
                            }
                            .padding(25)
                            .background(LinearGradient(colors: [.teal, .dentalDarkBlue], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .cornerRadius(24)
                            .shadow(color: .black.opacity(0.15), radius: 20, y: 10)
                            .padding(.horizontal)
                            
                            // 2. Variables
                            VStack(spacing: 20) {
                                Text("CONFIGURE TREATMENT VARIABLES")
                                    .font(.system(size: 10, weight: .black))
                                    .tracking(1)
                                    .foregroundColor(.teal)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, 25)
                                
                                VStack(spacing: 0) {
                                    Picker("Treatment", selection: $treatmentType) {
                                        ForEach(treatments, id: \.self) { Text($0) }
                                    }
                                    .pickerStyle(.wheel)
                                    .frame(height: 100)
                                    .background(Color.white.opacity(0.5))
                                    .cornerRadius(15)
                                    .padding(.horizontal)
                                    
                                    Divider().padding(.vertical, 10)
                                    
                                    TextField("Optional Patient ID", text: $patientIdInput)
                                        .keyboardType(.numberPad)
                                        .padding()
                                        .background(Color.white)
                                        .cornerRadius(12)
                                        .padding(.horizontal, 20)
                                        .shadow(color: .black.opacity(0.05), radius: 2)
                                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.gray.opacity(0.1), lineWidth: 1).padding(.horizontal, 20))
                                    
                                    Divider().padding(.vertical, 10)
                                    
                                    VStack(spacing: 20) {
                                        HStack {
                                            Text("UNITS (TEETH)").font(.system(size: 11, weight: .bold)).foregroundColor(.secondary)
                                            Spacer()
                                            Stepper("\(teethCount)", value: $teethCount, in: 1...32).fixedSize()
                                        }
                                        HStack {
                                            Text("SESSIONS REQ").font(.system(size: 11, weight: .bold)).foregroundColor(.secondary)
                                            Spacer()
                                            Stepper("\(sessions)", value: $sessions, in: 1...10).fixedSize()
                                        }
                                        VStack(alignment: .leading, spacing: 8) {
                                            Text("CLINICAL COMPLEXITY").font(.system(size: 11, weight: .bold)).foregroundColor(.secondary)
                                            Picker("Complexity", selection: $complexity) {
                                                ForEach(CoreMLCostEstimator.TreatmentComplexity.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                                            }.pickerStyle(.segmented)
                                        }
                                        VStack(alignment: .leading, spacing: 8) {
                                            Text("MATERIAL GRADE").font(.system(size: 11, weight: .bold)).foregroundColor(.secondary)
                                            Picker("Material", selection: $material) {
                                                ForEach(CoreMLCostEstimator.MaterialType.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                                            }.pickerStyle(.segmented)
                                        }
                                        VStack(alignment: .leading, spacing: 10) {
                                            Text("PATIENT PROFILE").font(.system(size: 11, weight: .bold)).foregroundColor(.teal)
                                            
                                            HStack {
                                                Text("Age: \(patientAge)").font(.caption).foregroundColor(.secondary)
                                                Slider(value: Binding(get: { Double(patientAge) }, set: { patientAge = Int($0) }), in: 1...100, step: 1)
                                            }
                                            
                                            HStack {
                                                Text("Hygiene").font(.caption).foregroundColor(.secondary)
                                                Slider(value: Binding(get: { Double(hygieneRating) }, set: { hygieneRating = Int($0) }), in: 1...10, step: 1)
                                            }
                                            
                                            HStack {
                                                Text("Urgency").font(.caption).foregroundColor(.secondary)
                                                Slider(value: Binding(get: { Double(urgencyRating) }, set: { urgencyRating = Int($0) }), in: 1...10, step: 1)
                                            }
                                        }
                                        .padding(.top, 10)
                                    }
                                    .padding(20)
                                    .background(Color.white)
                                    .cornerRadius(20)
                                    .padding(.horizontal)
                                }
                            }
                            
                            // 3. Premium AI Report
                            if let result = premiumResult {
                                VStack(spacing: 20) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("PREMIUM CLINICAL SCORE")
                                                .font(.system(size: 10, weight: .black))
                                                .foregroundColor(.teal)
                                            Text("PERSONAL DENTAL HEALTH SCORE")
                                                .font(.system(size: 14, weight: .bold))
                                                .foregroundColor(.dentalDarkBlue)
                                        }
                                        Spacer()
                                        
                                        // Circular Score
                                        ZStack {
                                            Circle()
                                                .stroke(Color.teal.opacity(0.1), lineWidth: 8)
                                                .frame(width: 70, height: 70)
                                            Circle()
                                                .trim(from: 0, to: CGFloat(result.healthScore) / 100)
                                                .stroke(LinearGradient(colors: [.teal, .cyan], startPoint: .top, endPoint: .bottom), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                                                .frame(width: 70, height: 70)
                                                .rotationEffect(.degrees(-90))
                                            VStack(spacing: -2) {
                                                Text("\(result.healthScore)")
                                                    .font(.system(size: 20, weight: .black, design: .rounded))
                                                Text("pts")
                                                    .font(.system(size: 8, weight: .bold))
                                                    .foregroundColor(.secondary)
                                            }
                                            .foregroundColor(.dentalDarkBlue)
                                        }
                                        .shadow(color: .teal.opacity(0.2), radius: 5, y: 3)
                                    }
                                    
                                    HStack {
                                        Label("PREMIUM AI ANALYSIS", systemImage: "crown.fill")
                                            .font(.system(size: 9, weight: .black))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Color.dentalDarkBlue)
                                            .cornerRadius(6)
                                        Spacer()
                                    }
                                    
                                    // Escalation Warning
                                    VStack(alignment: .leading, spacing: 12) {
                                        HStack {
                                            Image(systemName: "flame.fill").foregroundColor(.orange)
                                            Text("COST ESCALATION PREDICTOR")
                                                .font(.system(size: 12, weight: .black))
                                                .foregroundColor(.orange)
                                        }
                                        
                                        Text("AI warns: \"If treatment is delayed by 6 months, expected cost may increase by \(result.escalationPercentage)%–\(result.escalationPercentage + 15)%.\"")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundColor(.orange.opacity(0.8))
                                            .padding(12)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .background(Color.orange.opacity(0.1))
                                            .cornerRadius(10)
                                        
                                        Text(result.delayWarning)
                                            .font(.system(size: 12))
                                            .italic()
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    // Improvement Tips
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("RESTORATIVE STRATEGY TIPS")
                                            .font(.system(size: 10, weight: .black))
                                            .foregroundColor(.secondary)
                                        
                                        ForEach(result.improvementTips, id: \.self) { tip in
                                            HStack(alignment: .top) {
                                                Image(systemName: "checkmark.circle.fill").foregroundColor(.teal).font(.system(size: 12))
                                                Text(tip).font(.system(size: 12)).foregroundColor(.primary)
                                            }
                                        }
                                    }
                                    
                                    Button(action: { /* Share Logic */ }) {
                                        HStack {
                                            Text("Generate Sharable Patient Report")
                                            Image(systemName: "square.and.arrow.up")
                                        }
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.teal)
                                        .padding(.vertical, 10)
                                        .frame(maxWidth: .infinity)
                                        .background(Color.teal.opacity(0.1))
                                        .cornerRadius(12)
                                    }
                                    .padding(.top, 5)
                                }
                                .padding(25)
                                .background(Color.white)
                                .cornerRadius(24)
                                .shadow(color: .black.opacity(0.06), radius: 15, x: 0, y: 10)
                                .padding(.horizontal)
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                            }
                            
                            // 4. AI Explanation
                            if !aiExplanation.isEmpty {
                                VStack(alignment: .leading, spacing: 15) {
                                    HStack {
                                        Image(systemName: "sparkles").foregroundColor(.dentalDarkBlue)
                                        Text("AI CLINICAL JUSTIFICATION").font(.system(size: 12, weight: .black)).foregroundColor(.dentalDarkBlue)
                                    }
                                    
                                    // Strip markdown artifacts manually just in case
                                    let cleanText = aiExplanation.replacingOccurrences(of: "```markdown", with: "").replacingOccurrences(of: "```", with: "")

                                    Text(LocalizedStringKey(cleanText))
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundColor(.primary)
                                        .lineSpacing(4)
                                        .multilineTextAlignment(.leading)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .padding(15)
                                        .background(Color.teal.opacity(0.1))
                                        .cornerRadius(12)
                                    
                                    if isSaved {
                                        HStack {
                                            Image(systemName: "checkmark.seal.fill").foregroundColor(.teal)
                                            Text("Logged to Database").font(.system(size: 10, weight: .bold)).foregroundColor(.secondary)
                                        }.padding(.top, 5)
                                    }
                                }
                                .padding(20)
                                .background(Color.white)
                                .cornerRadius(20)
                                .padding(.horizontal)
                                .shadow(color: .black.opacity(0.05), radius: 10, y: 5)
                            }
                            
                            // 4. Action Buttons
                            HStack(spacing: 15) {
                                Button(action: analyzeEstimate) {
                                    HStack {
                                        if isCalculating { ProgressView().tint(.white) }
                                        else {
                                            Text("Analyze")
                                            Image(systemName: "brain.head.profile")
                                        }
                                    }
                                    .font(.system(size: 14, weight: .black))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(Color.teal)
                                    .cornerRadius(16)
                                }
                                .disabled(isCalculating)
                                
                                Button(action: saveLog) {
                                    HStack {
                                        if isSaving { ProgressView().tint(.white) }
                                        else if isSaved {
                                            Text("Log Saved")
                                            Image(systemName: "checkmark.circle.fill")
                                        } else {
                                            Text("Save Log")
                                            Image(systemName: "arrow.down.doc.fill")
                                        }
                                    }
                                    .font(.system(size: 14, weight: .black))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background((isSaving || isSaved) ? Color.gray : Color.dentalDarkBlue)
                                    .cornerRadius(16)
                                }
                                .disabled(isSaving || isSaved)
                            }
                            .padding(.horizontal, 20)
                            
                            Spacer().frame(height: 50)
                        }
                    }
                }
            }
        }
        .onChange(of: treatmentType) { _ in updateEst() }
        .onChange(of: teethCount) { _ in updateEst() }
        .onChange(of: sessions) { _ in updateEst() }
        .onChange(of: complexity) { _ in updateEst() }
        .onChange(of: material) { _ in updateEst() }
        .onAppear {
            loadPricing()
        }
    }
    
    private func loadPricing() {
        APIService.getTreatmentCatalog(dentistId: dentistId) { result in
            DispatchQueue.main.async {
                self.isLoadingPricing = false
                if case .success(let data) = result {
                    var prices: [String: Double] = [:]
                    var names: [String] = []
                    
                    for item in data {
                        if let name = item["name"] as? String {
                            // Map long DB names to short App keys
                            var key = name
                            if name.contains("(CD)") { key = "CD" }
                            else if name.contains("(RPD)") { key = "RPD" }
                            else if name.contains("(RCT)") { key = "RCT" }
                            else if name.contains("(FMR)") { key = "FMR" }
                            
                            names.append(key)
                            
                            // Prioritize custom_cost, then default_cost
                            if let custom = item["custom_cost"] as? Double, custom > 0 {
                                prices[key] = custom
                            } else if let customStr = item["custom_cost"] as? String, let d = Double(customStr), d > 0 {
                                prices[key] = d
                            } else if let def = item["default_cost"] as? Double {
                                prices[key] = def
                            }
                        }
                    }
                    if !names.isEmpty { self.treatments = names }
                    self.pricelist = prices
                    self.updateEst() // Refresh with new prices
                } else {
                    self.updateEst() // Fallback
                }
            }
        }
    }
    
    private func updateEst() {
        self.estimation = CoreMLCostEstimator.estimate(
            treatmentType: treatmentType,
            teethCount: teethCount,
            sessions: sessions,
            complexity: complexity,
            material: material,
            customPricelist: pricelist
        )
        self.isSaved = false
    }
    
    private func analyzeEstimate() {
        guard let est = estimation else { return }
        isCalculating = true
        isSaved = false
        
        let context = AssistantContext(
            treatmentName: treatmentType,
            estimatedCost: est.baseCost,
            numberOfVisits: sessions,
            clinicType: "ProstoCalc Estimate",
            toothDetails: "\(teethCount) Teeth / \(complexity.rawValue) Complexity / \(material.rawValue) Material",
            patientAge: patientAge,
            hygieneRating: hygieneRating,
            urgencyRating: urgencyRating
        )
        
        // Parallel Analysis
        let group = DispatchGroup()
        
        group.enter()
        nanobot.generateSmartExplanation(context: context, isDetailed: true) { result in
            DispatchQueue.main.async {
                if case .success(let explanation) = result {
                    self.aiExplanation = explanation
                }
                group.leave()
            }
        }
        
        group.enter()
        nanobot.generatePremiumAnalysis(context: context) { result in
            DispatchQueue.main.async {
                if case .success(let premium) = result {
                    withAnimation(.spring()) {
                        self.premiumResult = premium
                    }
                }
                group.leave()
            }
        }
        
        group.notify(queue: .main) {
            self.isCalculating = false
        }
    }
    
    private func saveLog() {
        guard !isSaving, !isSaved else { return }
        // Ensure we have data. Ideally, aiExplanation should be populated by analyzeEstimate.
        // If empty, let's use a default or check if estimation exists.
        guard let est = estimation else { return }
        
        let finalExplanation = aiExplanation.isEmpty ? "Standard cost estimation calculated based on clinic parameters." : aiExplanation
        
        isSaving = true
        
        let pid = Int(patientIdInput)
        let payload: [String: Any] = [
            "user_id": dentistId,
            "patient_id": pid ?? NSNull(),
            "dentist_id": dentistId,
            "total_cost": est.baseCost,
            "confidence": est.confidenceScore,
            "mode": "calculator",
            "explanation": finalExplanation, // Atomic Save
            "language": "en",
            "context": "calculator",
            "items": [[
                "name": treatmentType,
                "cost": est.baseCost / Double(teethCount),
                "quantity": teethCount,
                "subtotal": est.baseCost,
                "source": pricelist[treatmentType] != nil ? "dentist_catalog" : "ai_adjusted"
            ]]
        ]
        
        APIService.saveCostEstimation(data: payload) { result in
            DispatchQueue.main.async {
                if case .success(_) = result {
                    self.isSaving = false
                    self.isSaved = true
                    
                    // Navigate to Dashboard after 1 second for a smooth transition
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        self.selectedTab = 0 
                    }
                } else {
                    self.isSaving = false
                }
            }
        }
    }
}

#Preview {
    DentistCostCalculatorView(selectedTab: .constant(3))
}
