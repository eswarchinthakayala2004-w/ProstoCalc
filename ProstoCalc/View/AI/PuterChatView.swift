import SwiftUI
import WebKit

struct PuterChatView: View {
    @Environment(\.dismiss) var dismiss
    var userId: String
    var role: String
    var isTabRoot: Bool = false
    var onBack: (() -> Void)? = nil
    
    var body: some View {
        NativeAssistantView(userId: userId, role: role, onBack: onBack)
            .navigationTitle("Prosto AI Assistant")
            .navigationBarTitleDisplayMode(.inline)
    }
}


