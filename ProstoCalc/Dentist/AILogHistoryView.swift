import SwiftUI

struct AILog: Identifiable {
    let id: Int
    let data: [String: Any]
}

struct AILogHistoryView: View {
    @Environment(\.dismiss) var dismiss
    let dentistId: Int
    @State private var logs: [AILog] = []
    @State private var isLoading = true
    
    var body: some View {
        ZStack {
            DentalBackgroundView(animate: true, isDentist: true)
                .ignoresSafeArea()
            
            if isLoading {
                ProgressView("Syncing AI Logs...")
                    .tint(.teal)
            } else if logs.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 50))
                        .foregroundColor(.teal.opacity(0.3))
                    Text("NO CLINICAL DATA")
                        .font(.system(size: 14, weight: .black))
                        .foregroundColor(.teal)
                    Text("Utilize the Cost Calculator or Treatment Planner to generate AI insights.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
            } else {
                ScrollView {
                    VStack(spacing: 18) {
                        ForEach(logs) { log in
                            NavigationLink(destination: AILogDetailView(log: log.data)) {
                                logCard(log: log.data)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 25)
                }
            }
        }
        .navigationTitle("AI Clinical Registry")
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
        .onAppear { loadLogs() }
    }
    
    private func logCard(log: [String: Any]) -> some View {
        let date = log["created_at"] as? String ?? "Unknown Date"
        let cost = (log["total_estimated_cost"] as? Double) ?? (Double(log["total_estimated_cost"] as? String ?? "0") ?? 0.0)
        let mode = log["mode"] as? String ?? "calculator"
        
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text(mode == "calculator" ? "ESTIMATION LOG" : "TREATMENT PLAN")
                        .font(.system(size: 10, weight: .black))
                        .tracking(1.5)
                        .foregroundColor(mode == "calculator" ? .blue : .teal)
                    
                    Text(log["patient_name"] as? String ?? "Clinical Assessment")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.dentalDarkBlue)
                    
                    HStack(spacing: 5) {
                        Image(systemName: "calendar")
                            .font(.system(size: 10))
                        Text(date.formattedDate())
                    }
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("₹\(cost, specifier: "%.0f")")
                        .font(.system(size: 20, weight: .black, design: .rounded))
                        .foregroundColor(.teal)
                    Text("ESTIMATE")
                        .font(.system(size: 8, weight: .black))
                        .foregroundColor(.secondary)
                }
            }
            
            Divider()
            
            HStack {
                Image(systemName: "sparkles")
                    .font(.caption)
                Text("View Clinical Analysis")
                    .font(.system(size: 12, weight: .bold))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
            }
            .foregroundColor(.secondary)
        }
        .padding(16)
        .background(Color.white.opacity(0.9))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, y: 5)
    }
    
    private func loadLogs() {
        APIService.getAICostLogs(dentistId: dentistId) { result in
            DispatchQueue.main.async {
                self.isLoading = false
                if case .success(let data) = result {
                    self.logs = data.map { dict in
                        AILog(id: dict["id"] as? Int ?? UUID().hashValue, data: dict)
                    }
                }
            }
        }
    }
}

struct AILogDetailView: View {
    @Environment(\.dismiss) var dismiss
    let log: [String: Any]
    
    // Safety helper for cost
    private var totalCost: Double {
        if let d = log["total_estimated_cost"] as? Double { return d }
        if let s = log["total_estimated_cost"] as? String, let d = Double(s) { return d }
        return 0.0
    }
    
    var body: some View {
        ZStack {
            DentalBackgroundView(animate: false, isDentist: true)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 25) {
                    // 1. Receipt Header
                    VStack(spacing: 0) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("CLINICAL RECORD")
                                    .font(.system(size: 10, weight: .black))
                                    .tracking(2)
                                    .foregroundColor(.white.opacity(0.6))
                                Text("#\(log["id"] as? Int ?? 0)")
                                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                                    .foregroundColor(.white)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("TOTAL VALUE")
                                    .font(.system(size: 10, weight: .black))
                                    .tracking(2)
                                    .foregroundColor(.white.opacity(0.6))
                                Text("₹\(totalCost, specifier: "%.2f")")
                                    .font(.system(size: 24, weight: .black))
                                    .foregroundColor(.teal)
                            }
                        }
                        .padding(25)
                        .background(Color.dentalDarkBlue)
                        
                        Divider().background(Color.white.opacity(0.1))
                        
                        // Metadata
                        HStack {
                            Label("AI Assisted", systemImage: "sparkles")
                            Spacer()
                            Text((log["created_at"] as? String ?? "").formattedDate())
                        }
                        .font(.caption.bold())
                        .foregroundColor(.white.opacity(0.8))
                        .padding(15)
                        .background(Color.dentalDarkBlue.opacity(0.9))
                    }
                    .iconCornerRadius(20)
                    .shadow(color: .black.opacity(0.2), radius: 15, y: 10)
                    .padding(.horizontal)
                    
                    // 2. Procedural Breakdown
                    if let items = log["items"] as? [[String: Any]] {
                        VStack(alignment: .leading, spacing: 0) {
                            Text("PROCEDURAL BREAKDOWN")
                                .font(.system(size: 10, weight: .black))
                                .foregroundColor(.secondary)
                                .padding(.leading, 20)
                                .padding(.bottom, 10)
                            
                            VStack(spacing: 1) { // List look
                                ForEach(items.indices, id: \.self) { i in
                                    let item = items[i]
                                    let sub = (item["subtotal"] as? Double) ?? (Double(item["subtotal"] as? String ?? "0") ?? 0.0)
                                    let name = item["treatment_name"] as? String ?? "Treatment"
                                    
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(name)
                                                .font(.system(size: 14, weight: .bold))
                                                .foregroundColor(.dentalDarkBlue)
                                        }
                                        Spacer()
                                        VStack(alignment: .trailing, spacing: 2) {
                                            Text("₹\(sub, specifier: "%.0f")")
                                                .font(.system(size: 15, weight: .black))
                                                .foregroundColor(.primary)
                                            Text("Unit Cost Applicable") // Placeholder as we might not have unit cost in log depending on schema
                                                .font(.caption2)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    .padding(16)
                                    .background(Color.white)
                                }
                            }
                            .cornerRadius(16)
                            .shadow(color: .black.opacity(0.05), radius: 5)
                            .padding(.horizontal)
                        }
                    }
                    
                    // 3. AI Explanation
                    let explanations = log["explanations"] as? [[String: Any]] ?? []
                    if !explanations.isEmpty {
                        ForEach(explanations.indices, id: \.self) { i in
                            VStack(alignment: .leading, spacing: 0) {
                                HStack {
                                    Image(systemName: "brain.head.profile")
                                        .foregroundColor(.white)
                                    Text("AI CLINICAL JUSTIFICATION")
                                        .font(.system(size: 11, weight: .black))
                                        .foregroundColor(.white)
                                }
                                .padding(15)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(LinearGradient(colors: [.teal, .blue], startPoint: .topLeading, endPoint: .bottomTrailing))
                                
                                let rawText = (explanations[i]["explanation_text"] as? String) ?? 
                                              (explanations[i]["explanation"] as? String) ?? ""
                                
                                if !rawText.isEmpty {
                                    let cleanText = rawText
                                        .replacingOccurrences(of: "```markdown", with: "")
                                        .replacingOccurrences(of: "```", with: "")
                                        .trimmingCharacters(in: .whitespacesAndNewlines)

                                    Text(LocalizedStringKey(cleanText))
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.dentalDarkBlue)
                                        .lineSpacing(6)
                                        .padding(20)
                                        .background(Color.white)
                                } else {
                                    Text("Clinical justification content is currently unavailable for this record.")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.secondary)
                                        .padding(25)
                                        .background(Color.white)
                                        .frame(maxWidth: .infinity, alignment: .center)
                                }
                            }
                            .cornerRadius(20)
                            .shadow(color: .teal.opacity(0.1), radius: 10, y: 5)
                            .padding(.horizontal)
                        }
                    } else {
                        VStack(spacing: 15) {
                            Image(systemName: "doc.text.magnifyingglass")
                                .font(.system(size: 30))
                                .foregroundColor(.gray.opacity(0.3))
                            Text("No detailed AI analysis text found for this log.")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.secondary)
                        }
                        .padding(40)
                    }
                    
                    Spacer().frame(height: 50)
                }
                .padding(.top, 20)
            }
        }
        .navigationTitle("Clinical Log")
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
    }
}

extension View {
    func iconCornerRadius(_ radius: CGFloat) -> some View {
        self.clipShape(RoundedRectangle(cornerRadius: radius))
    }
}
