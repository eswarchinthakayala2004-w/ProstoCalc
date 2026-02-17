import SwiftUI

struct AIMessage: Identifiable {
    let id = UUID()
    let text: String
    let isUser: Bool
    let timestamp: Date = Date()
}

struct NativeAssistantView: View {
    @StateObject private var nanobot = NanobotService.shared
    @State private var messages: [AIMessage] = [
        AIMessage(text: "Hello! I am your Prosto AI Nanobot. I can help explain your treatment plan costs and workflow.", isUser: false)
    ]
    @State private var inputText: String = ""
    @Environment(\.dismiss) var dismiss
    
    var userId: String
    var role: String
    var onBack: (() -> Void)? = nil
    
    private var isDentist: Bool {
        role.lowercased() == "dentist"
    }
    
    private var primaryColor: Color {
        isDentist ? Color.dentalCyan : Color.blue
    }
    
    var body: some View {
        ZStack {
            DentalBackgroundView(animate: true, isDentist: isDentist)
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Professional Header with Integrity Status
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("CLINICAL AI ENGINE")
                            .font(.system(size: 10, weight: .black))
                            .tracking(1.5)
                            .foregroundColor(isDentist ? Color.dentalCyan : Color.blue)
                        
                        HStack(spacing: 6) {
                            Circle()
                                .fill(planData != nil ? Color.green : Color.orange)
                                .frame(width: 6, height: 6)
                            Text(planData != nil ? "CASE DOSSIER LOADED" : "GENERAL KNOWLEDGE MODE")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.secondary)
                        }
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color.white.opacity(0.6))
                
                // Chat History
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 20) {
                            ForEach(messages) { message in
                                AIChatBubble(message: message, isDentist: isDentist)
                            }
                            
                            if nanobot.isGenerating {
                                HStack {
                                    AITypingIndicator(role: role)
                                    Spacer()
                                }
                                .padding(.horizontal)
                            }
                        }
                        .padding()
                    }
                    .onChange(of: messages.count) { _ in
                        if let lastId = messages.last?.id {
                            withAnimation {
                                proxy.scrollTo(lastId, anchor: .bottom)
                            }
                        }
                    }
                }
                
                // Professional Quick Actions
                VStack(spacing: 0) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            QuickActionChip(title: "Cost Analysis", icon: "indianrupeesign.circle.fill", isDentist: isDentist) {
                                sendQuickQuery("Explain the professional cost breakdown for my plan.")
                            }
                            QuickActionChip(title: "Procedure Timeline", icon: "calendar.badge.clock", isDentist: isDentist) {
                                sendQuickQuery("Detail the treatment timeline and session sequence.")
                            }
                            QuickActionChip(title: "Clinical Risk", icon: "shield.lefthalf.filled", isDentist: isDentist) {
                                sendQuickQuery("Analyze potential clinical risks or prerequisites.")
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                    }
                    .background(Color.white.opacity(0.8))
                    
                    Divider()
                    
                    // Input Area
                    VStack(spacing: 12) {
                        HStack(spacing: 12) {
                            TextField("Consult the AI Assistant...", text: $inputText)
                                .padding(14)
                                .background(Color.white)
                                .cornerRadius(25)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 25)
                                        .stroke(primaryColor.opacity(0.1), lineWidth: 1)
                                )
                                .onSubmit(sendMessage)
                            
                            Button(action: sendMessage) {
                                ZStack {
                                    Circle()
                                        .fill(inputText.isEmpty ? Color.gray.opacity(0.1) : primaryColor)
                                        .frame(width: 44, height: 44)
                                    Image(systemName: "paperplane.fill")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(inputText.isEmpty ? .gray : .white)
                                }
                            }
                            .disabled(inputText.isEmpty || nanobot.isGenerating)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        
                        Text("ProstoCalc AI: Precision Clinical Logic • Confidential")
                            .font(.system(size: 9, weight: .bold))
                            .tracking(0.5)
                            .foregroundColor(.gray.opacity(0.6))
                            .padding(.bottom, 12)
                    }
                    .background(.ultraThinMaterial)
                }
            }
        }
        .navigationTitle("Clinical Intelligence")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    if let onBack = onBack {
                        onBack()
                    } else {
                        dismiss()
                    }
                }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .bold))
                    .foregroundColor(primaryColor)
                }
            }
        }
        .onAppear(perform: loadHistory)
    }
    
    private func sendQuickQuery(_ query: String) {
        inputText = query
        sendMessage()
    }
    
    @State private var planData: [String: Any]? = nil
    
    private func loadPlan() {
        // Only fetch if role is patient
        guard role.lowercased() == "patient", let pId = Int(userId) else { return }
        
        APIService.getLatestConsultation(patientId: pId) { result in
            if case .success(let con) = result, let conData = con {
                let requestId = Int(String(describing: conData["id"] ?? "0")) ?? 0
                APIService.getTreatmentPlan(requestId: requestId) { planResult in
                    if case .success(let plan) = planResult {
                        DispatchQueue.main.async {
                            self.planData = plan
                        }
                    }
                }
            }
        }
    }
    
    private func loadHistory() {
        loadPlan() // Also load plan context
        APIService.getAIChatHistory(userId: userId, role: role.lowercased()) { result in
            if case .success(let items) = result {
                DispatchQueue.main.async {
                    if !items.isEmpty {
                        self.messages = items.flatMap { item -> [AIMessage] in
                            let userMsg = AIMessage(text: item["message"] as? String ?? "", isUser: true)
                            let aiMsg = AIMessage(text: item["response"] as? String ?? "", isUser: false)
                            return [userMsg, aiMsg]
                        }
                    }
                }
            }
        }
    }
    
    private func sendMessage() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        
        let userMessage = AIMessage(text: text, isUser: true)
        messages.append(userMessage)
        
        // Prepare context from loaded plan data
        var cost: Double? = nil
        var visits: Int? = nil
        var treatment: String = text
        
        if let plan = planData {
            let items = plan["items"] as? [[String: Any]] ?? []
            let total = items.reduce(0.0) { $0 + (Double(String(describing: $1["cost"] ?? "0")) ?? 0.0) }
            let totalVisits = items.reduce(0) { $0 + (Int(String(describing: $1["sessions_estimate"] ?? "1")) ?? 1) }
            
            cost = total
            visits = totalVisits
            
            // If the user text is generic, use the plan summary
            if text.lowercased().contains("this treatment") || text.lowercased().contains("my plan") {
                treatment = items.map { $0["name"] as? String ?? "" }.joined(separator: ", ")
                if treatment.isEmpty { treatment = text }
            }
        }
        
        let context = AssistantContext(
            treatmentName: treatment,
            estimatedCost: cost,
            numberOfVisits: visits,
            clinicType: nil,
            toothDetails: nil
        )
        
        inputText = ""
        
        nanobot.generateSmartExplanation(context: context, isDetailed: false) { result in
            if case .success(let response) = result {
                messages.append(AIMessage(text: response, isUser: false))
                
                // SAVE TO DATABASE
                APIService.saveAIChat(userId: userId, role: role.lowercased(), message: text, response: response) { _ in
                    print("NativeAssistantView: Chat saved to cloud.")
                }
            }
        }
    }
}

struct AIChatBubble: View {
    let message: AIMessage
    var isDentist: Bool = false
    
    private var primaryColor: Color {
        isDentist ? Color.dentalCyan : Color.blue
    }
    
    private var primaryDarkColor: Color {
        isDentist ? Color(hex: "0891B2") : Color(hex: "1D4ED8") // Slightly darker cyan for gradient
    }
    
    var body: some View {
        HStack {
            if message.isUser { Spacer() }
            
            VStack(alignment: message.isUser ? .trailing : .leading, spacing: 4) {
                Text(LocalizedStringKey(message.text))
                    .padding(14)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .background(
                        message.isUser ? 
                        LinearGradient(colors: [primaryColor, primaryDarkColor], startPoint: .topLeading, endPoint: .bottomTrailing) : 
                        LinearGradient(colors: [Color.white.opacity(0.9), Color.white.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .foregroundColor(message.isUser ? .white : .dentalDarkBlue)
                    .aicornerRadius(20, corners: message.isUser ? [.topLeft, .topRight, .bottomLeft] : [.topLeft, .topRight, .bottomRight])
                    .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
                
                Text(formatTime(message.timestamp))
                    .font(.system(size: 8, weight: .bold))
                    .foregroundColor(.gray.opacity(0.5))
                    .padding(message.isUser ? .trailing : .leading, 8)
            }
            .frame(maxWidth: 300, alignment: message.isUser ? .trailing : .leading)
            
            if !message.isUser { Spacer() }
        }
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date).uppercased()
    }
}

struct AITypingIndicator: View {
    var role: String
    @State private var anim = false
    
    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<3) { i in
                Circle()
                    .fill((role.lowercased() == "dentist" ? Color.dentalCyan : Color.blue).opacity(0.6))
                    .frame(width: 5, height: 5)
                    .scaleEffect(anim ? 1.0 : 0.4)
                    .animation(.easeInOut(duration: 0.6).repeatForever().delay(Double(i) * 0.15), value: anim)
            }
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 18)
        .background(Color.white.opacity(0.8))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.03), radius: 5)
        .onAppear { anim = true }
    }
}

// Rounded corners helper
extension View {
    func aicornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(AIRoundedCorner(radius: radius, corners: corners))
    }
}

struct AIRoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

struct QuickActionChip: View {
    let title: String
    let icon: String
    var isDentist: Bool = false
    let action: () -> Void
    
    private var primaryColor: Color {
        isDentist ? Color.dentalCyan : Color.blue
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                Text(title)
                    .font(.system(size: 11, weight: .black))
                    .tracking(0.5)
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 16)
            .background(Color.white)
            .foregroundColor(primaryColor)
            .cornerRadius(12)
            .shadow(color: primaryColor.opacity(0.1), radius: 5, y: 3)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(primaryColor.opacity(0.1), lineWidth: 1)
            )
        }
    }
}
