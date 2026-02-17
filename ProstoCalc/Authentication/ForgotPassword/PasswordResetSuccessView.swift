import SwiftUI

struct PasswordResetSuccessView: View {
    @Environment(\.dismiss) var dismiss
    @State private var animate = false
    
    var body: some View {
        ZStack {
            DentalBackgroundView(animate: true)
            
            VStack(spacing: 30) {
                Spacer()
                
                // Animated Success Icon
                ZStack {
                    Circle()
                        .fill(Color.green.opacity(0.1))
                        .frame(width: 120, height: 120)
                        .scaleEffect(animate ? 1.0 : 0.5)
                    
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 70))
                        .foregroundColor(.green)
                        .scaleEffect(animate ? 1.0 : 0.5)
                }
                
                VStack(spacing: 12) {
                    Text("Session Restored")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.dentalDarkBlue)
                    
                    Text("Your password has been successfully updated. You may now establish a secure connection.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                
                Spacer()
                
                Button(action: {
                    // This should pop back to the role selection or login page
                    // Since we're in a deep navigation stack, we might need a better way to go "home"
                    // For now, let's just dismiss or notify the app to reset navigation
                    UserDefaults.standard.set(true, forKey: "passwordResetCompleted")
                    NotificationCenter.default.post(name: NSNotification.Name("ResetToLogin"), object: nil)
                }) {
                    Text("Go to Login")
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(LinearGradient(colors: [.dentalDarkBlue, .blue], startPoint: .leading, endPoint: .trailing))
                        .foregroundColor(.white)
                        .cornerRadius(18)
                        .shadow(color: .blue.opacity(0.3), radius: 10, y: 5)
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 30)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                animate = true
            }
        }
    }
}
