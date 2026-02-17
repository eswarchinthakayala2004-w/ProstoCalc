import SwiftUI
import Foundation

struct AIHybridCostEstimatorView: View {
    let dentistId: Int
    @State private var treatmentType = "Extraction"
    @State private var teethCount = 1
    @State private var sessions = 1
    @State private var complexity: CoreMLCostEstimator.TreatmentComplexity = .medium
    @State private var material: CoreMLCostEstimator.MaterialType = .standard
    
    @State private var estimation: CoreMLCostEstimator.EstimationResult?
    @State private var aiExplanation = ""
    @State private var isCalculatingServer = false
    @State private var customCosts: [String: Double] = [:]
    @State private var isLoadingCosts = true
    
    let treatments = ["Extraction", "Crown", "Implant", "CD", "RPD", "RCT", "FMR"]
    
    var onAddPlan: (Double, String, String) -> Void // cost, explanation, treatmentName
    
    var body: some View {
        ZStack {
            DentalBackgroundView(animate: true, isDentist: true)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 25) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("NANOBOT ON-DEVICE AI")
                                .font(.system(size: 10, weight: .black))
                                .tracking(2)
                                .foregroundColor(.teal)
                            Text("Hybrid Estimation Engine")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(.dentalDarkBlue)
                        }
                        Spacer()
                        ZStack {
                            Circle().fill(Color.teal.opacity(0.1)).frame(width: 44, height: 44)
                            Image(systemName: "cpu.fill").foregroundColor(.teal)
                        }
                    }
                    .padding(.horizontal, 25)
                    .padding(.top, 30)
                    
                    // Main Estimation Card
                    if let est = estimation {
                        premiumEstimationCard(est)
                    }
                    
                    // Parameter Selection Tabs
                    VStack(spacing: 20) {
                        clinicalParameterSection
                        complexitySection
                    }
                    .padding(.horizontal, 20)
                    
                    // Professional AI Action
                    Button(action: runServerAI) {
                        HStack(spacing: 12) {
                            if isCalculatingServer {
                                ProgressView().tint(.white)
                            } else {
                                Image(systemName: "sparkles.tv.fill")
                                Text("Generate Full Clinical Breakdown")
                            }
                        }
                        .font(.system(size: 14, weight: .black))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(colors: [Color.teal, Color(hex: "0D9488")], startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(18)
                        .shadow(color: .teal.opacity(0.3), radius: 15, y: 8)
                    }
                    .padding(.horizontal, 20)
                    .disabled(isCalculatingServer)
                    
                    if !aiExplanation.isEmpty {
                        clinicalJustificationCard
                    }
                    
                    // Final Action
                    Button(action: {
                        if let est = estimation {
                            onAddPlan(est.baseCost, aiExplanation, treatmentType)
                        }
                    }) {
                        HStack {
                            Text("Inject into Treatment Design")
                            Image(systemName: "arrow.up.right.circle.fill")
                        }
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.dentalDarkBlue)
                        .cornerRadius(20)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .onAppear(perform: loadData)
        .onChange(of: treatmentType) { _ in updateEstimation() }
        .onChange(of: teethCount) { _ in updateEstimation() }
        .onChange(of: sessions) { _ in updateEstimation() }
        .onChange(of: complexity) { _ in updateEstimation() }
        .onChange(of: material) { _ in updateEstimation() }
    }
    
    private var clinicalParameterSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("CLINICAL PARAMETERS", systemImage: "list.bullet.rectangle.portrait")
                .font(.system(size: 10, weight: .black))
                .foregroundColor(.secondary)
            
            VStack(spacing: 0) {
                HStack {
                    Text("Procedure")
                        .font(.system(size: 15, weight: .semibold))
                    Spacer()
                    Picker("", selection: $treatmentType) {
                        ForEach(treatments, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.menu)
                    .tint(.teal)
                }
                .padding(.vertical, 12)
                
                Divider().background(Color.gray.opacity(0.1))
                
                Stepper(value: $teethCount, in: 1...32) {
                    HStack {
                        Text("Units / Teeth")
                            .font(.system(size: 15, weight: .semibold))
                        Spacer()
                        Text("\(teethCount)")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.teal)
                    }
                }
                .padding(.vertical, 12)
                
                Divider().background(Color.gray.opacity(0.1))
                
                Stepper(value: $sessions, in: 1...10) {
                    HStack {
                        Text("Expected Sessions")
                            .font(.system(size: 15, weight: .semibold))
                        Spacer()
                        Text("\(sessions)")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.teal)
                    }
                }
                .padding(.vertical, 12)
            }
            .padding(20)
            .background(Color.white.opacity(0.9))
            .cornerRadius(24)
            .shadow(color: .black.opacity(0.02), radius: 10, y: 5)
        }
    }
    
    private var complexitySection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("COMPLEXITY & MATERIAL", systemImage: "cube.transparent")
                .font(.system(size: 10, weight: .black))
                .foregroundColor(.secondary)
            
            VStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Bio-Complexity Level")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.primary)
                    Picker("Complexity", selection: $complexity) {
                        ForEach(CoreMLCostEstimator.TreatmentComplexity.allCases, id: \.self) {
                            Text($0.rawValue).tag($0)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Material Classification")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.primary)
                    Picker("Material", selection: $material) {
                        ForEach(CoreMLCostEstimator.MaterialType.allCases, id: \.self) {
                            Text($0.rawValue).tag($0)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .padding(20)
            .background(Color.white.opacity(0.9))
            .cornerRadius(24)
            .shadow(color: .black.opacity(0.02), radius: 10, y: 5)
        }
    }
    
    private func premiumEstimationCard(_ est: CoreMLCostEstimator.EstimationResult) -> some View {
        VStack(spacing: 15) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text("ON-DEVICE SLM PREDICTION")
                        .font(.system(size: 9, weight: .black))
                        .tracking(1)
                        .foregroundColor(.teal)
                    Text("₹\(Int(est.baseCost))")
                        .font(.system(size: 38, weight: .black, design: .rounded))
                        .foregroundColor(.dentalDarkBlue)
                }
                Spacer()
                ZStack {
                    Circle().fill(Color.teal.opacity(0.1)).frame(width: 50, height: 50)
                    Image(systemName: "checkmark.shield.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.teal)
                }
            }
            
            HStack(spacing: 30) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("CONFIDENCE")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(.secondary)
                    Text("\(Int(est.confidenceScore * 100))%")
                        .font(.system(size: 14, weight: .black))
                        .foregroundColor(.teal)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("PROJECTED RANGE")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(.secondary)
                    Text("₹\(Int(est.minRange)) - ₹\(Int(est.maxRange))")
                        .font(.system(size: 14, weight: .black))
                        .foregroundColor(.dentalDarkBlue)
                }
                Spacer()
            }
            .padding(.top, 5)
        }
        .padding(25)
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: .teal.opacity(0.1), radius: 20, y: 10)
        .padding(.horizontal, 20)
    }
    
    private var clinicalJustificationCard: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundColor(.teal)
                Text("CLINICAL ANALYTICS")
                    .font(.system(size: 10, weight: .black))
                    .tracking(1.5)
                    .foregroundColor(.teal)
            }
            
            Text(aiExplanation)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.dentalDarkBlue.opacity(0.8))
                .lineSpacing(6)
            
            HStack(spacing: 8) {
                Circle().fill(Color.green).frame(width: 6, height: 6)
                Text("Proprietary Medical Protocol Applied")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.secondary)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.9))
        .cornerRadius(24)
        .padding(.horizontal, 20)
    }
    
    private func loadData() {
        isLoadingCosts = true
        APIService.getTreatmentCatalog(dentistId: dentistId) { result in
            DispatchQueue.main.async {
                self.isLoadingCosts = false
                if case .success(let data) = result {
                    var map: [String: Double] = [:]
                    for item in data {
                        if let name = item["name"] as? String,
                           let cost = item["effective_cost"] as? Double {
                            map[name] = cost
                        }
                    }
                    self.customCosts = map
                    updateEstimation()
                }
            }
        }
    }
    
    private func updateEstimation() {
        self.estimation = CoreMLCostEstimator.estimate(
            treatmentType: treatmentType,
            teethCount: teethCount,
            sessions: sessions,
            complexity: complexity,
            material: material,
            customPricelist: customCosts
        )
    }
    
    private func runServerAI() {
        isCalculatingServer = true
        let payload: [String: Any] = [
            "dentist_id": dentistId,
            "treatment_type": treatmentType,
            "complexity": complexity.rawValue,
            "material": material.rawValue,
            "teeth_count": teethCount
        ]
        
        APIService.getServerAICostAnalysis(data: payload) { result in
            DispatchQueue.main.async {
                self.isCalculatingServer = false
                if case .success(let data) = result {
                    self.aiExplanation = data["clinical_justification"] as? String ?? ""
                    let finalCost = Double(String(describing: data["total_cost"] ?? "0")) ?? 0.0
                    
                    self.estimation = CoreMLCostEstimator.EstimationResult(
                        baseCost: finalCost,
                        minRange: finalCost * 0.98,
                        maxRange: finalCost * 1.02,
                        confidenceScore: 0.99
                    )
                }
            }
        }
    }
}
