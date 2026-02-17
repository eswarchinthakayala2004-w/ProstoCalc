import SwiftUI

struct Message: Identifiable {
    let id: Int
    let chatId: Int
    let senderRole: String
    let content: String
    let sentAt: String
}

struct SecureChatView: View {
    @State var chatId: Int
    let requestId: Int?
    let otherPartyName: String
    let myRole: String // "PATIENT" or "DENTIST"
    
    @State private var messages: [Message] = []
    @State private var newMessage = ""
    @State private var isLoading = false
    @State private var timer: Timer?
    @State private var internalRequestId: Int? = nil
    @State private var currentPlan: [String: Any]? = nil
    @State private var visitStatus: String? = nil
    @State private var showTimeline = false
    
    @Environment(\.dismiss) var dismiss
    
    var isThreadLocked: Bool {
        visitStatus == "visited"
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                DentalBackgroundView(animate: true, isDentist: myRole == "DENTIST")
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Professional Header Banner for Status
                    if isThreadLocked {
                        HStack {
                            Image(systemName: "lock.fill")
                            Text("This clinical thread is archived (Treatment Completed)")
                                .font(.system(size: 11, weight: .bold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.green.opacity(0.1))
                        .foregroundColor(.green)
                    } else if visitStatus == "postponed" {
                        HStack {
                            Image(systemName: "calendar.badge.clock")
                            Text("Session Postponed - Awaiting New Schedule")
                                .font(.system(size: 11, weight: .bold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.orange.opacity(0.1))
                        .foregroundColor(.orange)
                    }

                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(spacing: 24) {
                                if let plan = currentPlan {
                                    TreatmentPlanCard(plan: plan, myRole: myRole)
                                        .padding(.top, 15)
                                }
                                
                                // Spacer for top content spacing
                                Color.clear.frame(height: 10)
                                
                                ForEach(messages) { msg in
                                    ChatBubble(message: msg, 
                                              isFromMe: msg.senderRole == myRole,
                                              myRole: myRole)
                                        .id(msg.id)
                                }
                                
                                if isThreadLocked {
                                    VStack(spacing: 12) {
                                        Divider().padding(.horizontal, 40)
                                        Text("Official treatment session concluded on \(currentPlan?["actual_end_time"] as? String ?? "Completion").")
                                            .font(.system(size: 11, weight: .medium))
                                            .foregroundColor(.secondary)
                                            .multilineTextAlignment(.center)
                                            .padding(.horizontal, 40)
                                    }
                                    .padding(.top, 20)
                                    .padding(.bottom, 40)
                                }
                            }
                            .padding(.horizontal)
                        }
                        .onChange(of: messages.count) { _ in
                            scrollToBottom(proxy: proxy)
                        }
                    }
                    
                    // Input Area
                    VStack(spacing: 0) {
                        Divider().opacity(0.1)
                        if !isThreadLocked {
                            HStack(spacing: 12) {
                                TextField("Write clinical message...", text: $newMessage)
                                    .font(.system(size: 15, weight: .medium))
                                    .padding(14)
                                    .background(Color.white.opacity(0.5))
                                    .cornerRadius(24)
                                    .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.black.opacity(0.05), lineWidth: 1))
                                
                                Button(action: sendMessage) {
                                    ZStack {
                                        Circle()
                                            .fill(newMessage.trimmingCharacters(in: .whitespaces).isEmpty ? 
                                                  Color.gray : 
                                                  (myRole == "DENTIST" ? Color.teal : Color.blue))
                                            .frame(width: 48, height: 48)
                                            .shadow(color: (myRole == "DENTIST" ? Color.teal : Color.blue).opacity(0.2), radius: 8, y: 4)
                                        
                                        Image(systemName: "paperplane.fill")
                                            .font(.system(size: 18, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                }
                                .disabled(newMessage.trimmingCharacters(in: .whitespaces).isEmpty)
                            }
                            .padding(15)
                            .background(.ultraThinMaterial)
                        } else {
                            HStack {
                                Spacer()
                                Text("Messaging is disabled for completed treatments.")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.secondary)
                                Spacer()
                            }
                            .padding(25)
                            .background(Color.gray.opacity(0.05))
                        }
                    }
                }
            }
            .navigationTitle(otherPartyName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.secondary)
                            .padding(10)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.white.opacity(0.2), lineWidth: 1))
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    if let rId = internalRequestId ?? requestId {
                        Button(action: { showTimeline = true }) {
                            HStack(spacing: 6) {
                                Image(systemName: "clock.badge.checkmark.fill")
                                    .font(.system(size: 14))
                                Text("JOURNEY")
                                    .font(.system(size: 10, weight: .black))
                            }
                            .foregroundColor(.teal)
                            .padding(.vertical, 8)
                            .padding(.horizontal, 14)
                            .background(.ultraThinMaterial)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(Color.teal.opacity(0.2), lineWidth: 1))
                        }
                    }
                }
            }
            .onAppear {
                if chatId == 0, let reqId = requestId {
                    APIService.initChat(requestId: reqId) { result in
                        if case .success(let newChatId) = result {
                            self.chatId = newChatId
                            self.internalRequestId = reqId
                            loadMessages()
                            startTimer()
                            fetchRequestAndPlan()
                        }
                    }
                } else {
                    loadMessages()
                    startTimer()
                    fetchRequestAndPlan()
                }
            }
            .onDisappear {
                timer?.invalidate()
            }
            .sheet(isPresented: $showTimeline) {
                if let rId = internalRequestId ?? requestId {
                    TreatmentTimelineView(requestId: rId, isDentist: myRole == "DENTIST")
                }
            }
        }
    }
    
    private func scrollToBottom(proxy: ScrollViewProxy) {
        if let last = messages.last {
            withAnimation {
                proxy.scrollTo(last.id, anchor: .bottom)
            }
        }
    }
    
    private func fetchRequestAndPlan() {
        APIService.getChatDetails(chatId: chatId) { result in
            if case .success(let dict) = result, let rId = dict["request_id"] as? Int {
                DispatchQueue.main.async {
                    self.internalRequestId = rId
                    self.visitStatus = dict["visit_status"] as? String
                    
                    APIService.getTreatmentPlan(requestId: rId) { res in
                        if case .success(let plan) = res {
                            DispatchQueue.main.async { self.currentPlan = plan }
                        }
                    }
                }
            }
        }
    }
    
    private func loadMessages() {
        APIService.getMessages(chatId: chatId) { result in
            DispatchQueue.main.async {
                if case .success(let data) = result {
                    self.messages = data.compactMap { dict in
                        guard let id = dict["id"] as? Int,
                              let cId = dict["chat_id"] as? Int,
                              let role = dict["sender_role"] as? String,
                              let content = dict["message"] as? String,
                              let sentAt = dict["sent_at"] as? String else { return nil }
                        return Message(id: id, chatId: cId, senderRole: role, content: content, sentAt: sentAt)
                    }
                }
            }
        }
    }
    
    private func sendMessage() {
        let msgCopy = newMessage.trimmingCharacters(in: .whitespaces)
        guard !msgCopy.isEmpty else { return }
        newMessage = ""
        
        // Optimistic UI for smooth professional feel
        let tempId = Int.random(in: 100000...999999)
        let tempMsg = Message(id: tempId, chatId: chatId, senderRole: myRole, content: msgCopy, sentAt: "Just now")
        messages.append(tempMsg)
        
        let data: [String: Any] = [
            "chat_id": chatId,
            "sender_role": myRole,
            "message": msgCopy
        ]
        
        APIService.sendMessage(data: data) { result in
            if case .success = result {
                loadMessages()
            } else {
                // If failed, remove the temp message
                DispatchQueue.main.async {
                    self.messages.removeAll { $0.id == tempId }
                }
            }
        }
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { _ in
            loadMessages()
        }
    }
}

struct ChatBubble: View {
    let message: Message
    let isFromMe: Bool
    let myRole: String // "PATIENT" or "DENTIST"
    
    private var bubbleColor: Color {
        if isFromMe {
            // My message
            return myRole == "DENTIST" ? .teal : .blue
        } else {
            // Other person's message
            return myRole == "DENTIST" ? .blue : .teal
        }
    }
    
    var body: some View {
        HStack {
            if isFromMe { Spacer() }
            
            VStack(alignment: isFromMe ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .background {
                        if isFromMe {
                            LinearGradient(colors: [bubbleColor, bubbleColor.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        } else {
                            Color.clear.background(.ultraThinMaterial)
                        }
                    }
                    .foregroundColor(isFromMe ? .white : .primary)
                    .cornerRadius(22)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22)
                            .stroke(Color.white.opacity(isFromMe ? 0.0 : 0.5), lineWidth: 1)
                    )
                    .shadow(color: (isFromMe ? bubbleColor : Color.black).opacity(0.05), radius: 5, y: 2)
                
                Text(message.sentAt.formattedDateTime())
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.secondary.opacity(0.6))
                    .padding(isFromMe ? .trailing : .leading, 8)
            }
            .frame(maxWidth: 300, alignment: isFromMe ? .trailing : .leading)
            
            if !isFromMe { Spacer() }
        }
    }
}

struct TreatmentPlanCard: View {
    let plan: [String: Any]
    let myRole: String
    @State private var isExpanded = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Premium Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("TREATMENT DOSSIER ACTIVE")
                        .font(.system(size: 8, weight: .black))
                        .tracking(1)
                        .foregroundColor(.white.opacity(0.8))
                    Text("Clinical Analysis Sync")
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                }
                Spacer()
                Image(systemName: "checkmark.shield.fill")
                    .foregroundColor(.white)
            }
            .padding(18)
            .background(LinearGradient(colors: [.teal, Color(hex: "0D9488")], startPoint: .topLeading, endPoint: .bottomTrailing))
            
            // Core Details
            VStack(alignment: .leading, spacing: 15) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("TOTAL INVESTMENT")
                            .font(.system(size: 9, weight: .black))
                            .foregroundColor(.secondary)
                        let totalVal = Double(String(describing: plan["total_cost"] ?? "0")) ?? 0.0
                        Text("₹\(totalVal, specifier: "%.0f")")
                            .font(.system(size: 20, weight: .black, design: .rounded))
                            .foregroundColor(.dentalDarkBlue)
                    }
                    Spacer()
                    
                    if let sessions = (plan["items"] as? [[String: Any]])?.count {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("SESSIONS")
                                .font(.system(size: 9, weight: .black))
                                .foregroundColor(.secondary)
                            Text("\(sessions)")
                                .font(.system(size: 20, weight: .black, design: .rounded))
                                .foregroundColor(.teal)
                        }
                    }
                }
                
                if let aiEx = plan["ai_explanation"] as? String, (plan["share_ai_explanation"] as? Int ?? 1) == 1 || myRole == "DENTIST" {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Label("AI CASE INSIGHT", systemImage: "sparkles")
                                .font(.system(size: 10, weight: .black))
                                .foregroundColor(.indigo)
                            Spacer()
                            Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                                .font(.system(size: 10))
                                .foregroundColor(.indigo)
                        }
                        
                        Text(LocalizedStringKey(aiEx))
                            .font(.system(size: 12, weight: .medium))
                            .lineSpacing(3)
                            .foregroundColor(.secondary)
                            .lineLimit(isExpanded ? nil : 2)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.indigo.opacity(0.05))
                    .cornerRadius(12)
                    .onTapGesture { withAnimation { isExpanded.toggle() } }
                }
                
                if (plan["share_cost_details"] as? Int ?? 1) == 1 || myRole == "DENTIST" {
                    if let items = plan["items"] as? [[String: Any]] {
                        Divider()
                        Text("PROCEDURE NODES")
                            .font(.system(size: 9, weight: .black))
                            .foregroundColor(.secondary)
                        
                        ForEach(items.indices, id: \.self) { index in
                            let item = items[index]
                            HStack {
                                Text(item["treatment_name"] as? String ?? "")
                                    .font(.system(size: 12, weight: .bold))
                                if let tooth = item["tooth_number"] as? String, !tooth.isEmpty {
                                    Text("(#\(tooth))")
                                        .font(.system(size: 10))
                                        .foregroundColor(.secondary)
                                    }
                                Spacer()
                                let itemCost = Double(String(describing: item["cost_override"] ?? "0")) ?? 0.0
                                Text("₹\(itemCost, specifier: "%.0f")")
                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                                    .foregroundColor(.dentalDarkBlue)
                            }
                        }
                    }
                }
            }
            .padding(18)
            .background(.ultraThinMaterial)
        }
        .cornerRadius(24)
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.3), lineWidth: 1))
        .shadow(color: .black.opacity(0.05), radius: 20, y: 10)
        .padding(.horizontal)
    }
}

