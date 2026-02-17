import SwiftUI

struct NotificationItem: Identifiable, Codable {
    let id: Int
    let title: String
    let message: String
    let is_read: Int
    let created_at: String
    let related_id: Int?
    
    var isRead: Bool { is_read == 1 }
}

struct NotificationsView: View {
    @Environment(\.dismiss) var dismiss
    let userId: Int
    let userType: String // "PATIENT" or "DENTIST"
    
    @State private var notifications: [NotificationItem] = []
    @State private var isLoading = true
    
    var body: some View {
        ZStack {
            DentalBackgroundView(animate: true, isDentist: userType == "DENTIST")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.dentalDarkBlue)
                    }
                    
                    Spacer()
                    
                    Text("NOTIFICATIONS")
                        .font(.system(size: 14, weight: .black))
                        .tracking(2)
                        .foregroundColor(.dentalDarkBlue)
                    
                    Spacer()
                    
                    // Empty spacer to center title
                    Circle().fill(Color.clear).frame(width: 20, height: 20)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 20)
                
                if isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else if notifications.isEmpty {
                    Spacer()
                    VStack(spacing: 20) {
                        Image(systemName: "bell.slash")
                            .font(.system(size: 50))
                            .foregroundColor(.gray.opacity(0.3))
                        Text("No notifications yet")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                } else {
                    ScrollView {
                        VStack(spacing: 15) {
                            ForEach(notifications) { notif in
                                notificationCard(notif)
                            }
                        }
                        .padding(20)
                        .padding(.bottom, 50)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear(perform: loadNotifications)
    }
    
    private func notificationCard(_ notif: NotificationItem) -> some View {
        HStack(alignment: .top, spacing: 15) {
            ZStack {
                Circle()
                    .fill(notif.isRead ? Color.gray.opacity(0.1) : Color.blue.opacity(0.1))
                    .frame(width: 44, height: 44)
                
                Image(systemName: notif.isRead ? "bell.fill" : "bell.and.waves.left.and.right.fill")
                    .foregroundColor(notif.isRead ? .gray : .blue)
                    .font(.system(size: 18))
            }
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(notif.title)
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundColor(.dentalDarkBlue)
                    
                    Spacer()
                    
                    Text(formatDate(notif.created_at))
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.secondary)
                }
                
                Text(notif.message)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.8))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(notif.isRead ? Color.clear : Color.blue.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.02), radius: 10, x: 0, y: 5)
        .onTapGesture {
            if !notif.isRead {
                markAsRead(notif.id)
            }
        }
    }
    
    private func formatDate(_ dateStr: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        var date: Date? = formatter.date(from: dateStr)
        
        if date == nil {
            // Try ISO8601 fallback
            let isoFormatter = ISO8601DateFormatter()
            isoFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            date = isoFormatter.date(from: dateStr)
            
            if date == nil {
                isoFormatter.formatOptions = [.withInternetDateTime]
                date = isoFormatter.date(from: dateStr)
            }
        }
        
        if let actualDate = date {
            let relativeFormatter = RelativeDateTimeFormatter()
            relativeFormatter.unitsStyle = .short
            return relativeFormatter.localizedString(for: actualDate, relativeTo: Date())
        }
        
        return dateStr
    }
    
    private func loadNotifications() {
        APIService.getNotifications(userId: userId, userType: userType) { result in
            DispatchQueue.main.async {
                isLoading = false
                if case .success(let data) = result {
                    self.notifications = data
                }
            }
        }
    }
    
    private func markAsRead(_ id: Int) {
        APIService.markNotificationAsRead(notificationId: id) { _ in
            loadNotifications()
        }
    }
}
