import SwiftUI

struct CreateAccountView: View {
    // MARK: - State Properties
    @Environment(\.dismiss) var dismiss
    
    @State private var fullName = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var agreeToTerms = false
    
    @State private var animateEntry = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    // Password Validation Properties
    var hasMinLength: Bool { password.count >= 6 }
    var hasUppercase: Bool { password.rangeOfCharacter(from: .uppercaseLetters) != nil }
    var hasNumber: Bool { password.rangeOfCharacter(from: .decimalDigits) != nil }
    var hasSpecialChar: Bool { password.rangeOfCharacter(from: CharacterSet(charactersIn: "!@#$%^&*()_+\\-=\\[\\]{};':\"\\\\|,.<>\\/?")) != nil }
    var passwordsMatch: Bool { !password.isEmpty && password == confirmPassword }
    var isPasswordFormValid: Bool { hasMinLength && hasUppercase && hasNumber && hasSpecialChar && passwordsMatch }
    
    var body: some View {
        ZStack {
            // 1. Unified Background (The Grid)
            DentalBackgroundView(animate: true)
            
            VStack(spacing: 0) {
                // MARK: - Custom Navigation Bar
                HStack {
                    Button(action: { dismiss() }) {
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.left")
                            Text("Account Portal")
                        }
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.dentalDarkBlue)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 14)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule().stroke(Color.blue.opacity(0.1), lineWidth: 1)
                        )
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .zIndex(1)
                
                // MARK: - Scrollable Form Content
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        
                        // 1. Header Section
                        VStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .stroke(AngularGradient(colors: [.dentalCyan, .dentalDarkBlue, .dentalCyan], center: .center), lineWidth: 1)
                                    .frame(width: 95, height: 95)
                                    .opacity(0.3)
                                
                                Circle()
                                    .fill(Color.blue.opacity(0.05))
                                    .frame(width: 80, height: 80)
                                
                                Image(systemName: "doc.text.fill.viewfinder")
                                    .font(.system(size: 36, weight: .thin))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.dentalDarkBlue, .dentalCyan],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .shadow(color: .dentalCyan.opacity(0.4), radius: 10)
                            }
                            
                            VStack(spacing: 8) {
                                Text("New Patient Registration")
                                    .font(.system(size: 28, weight: .bold, design: .rounded))
                                    .foregroundColor(.dentalDarkBlue)
                                
                                Text("Initialize your secure clinical profile for AI-assisted diagnostics.")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.gray.opacity(0.8))
                                    .multilineTextAlignment(.center)
                                    .lineSpacing(4)
                                    .padding(.horizontal, 20)
                            }
                        }
                        .padding(.top, 20)
                        
                        Spacer().frame(height: 30)
                        
                        // 2. The Glass Form Card
                        VStack(spacing: 20) {
                            
                            // Input Group
                            VStack(spacing: 14) {
                                DentalInputView(text: $fullName, icon: "person.fill", placeholder: "Legal Full Name", isSecure: false)
                                    .textContentType(.name)
                                
                                DentalInputView(text: $email, icon: "envelope.fill", placeholder: "Email Address", isSecure: false, keyboardType: .emailAddress, autocapitalization: .never)
                                    .textContentType(.emailAddress)
                                
                                DentalInputView(text: $phone, icon: "phone.fill", placeholder: "Mobile Number", isSecure: false)
                                    .keyboardType(.phonePad)
                                
                                DentalInputView(text: $password, icon: "lock.fill", placeholder: "Create Security Key", isSecure: true)
                                
                                // Real-time Validation UI
                                VStack(alignment: .leading, spacing: 6) {
                                    PasswordRequirementRow(isMet: hasMinLength, text: "Minimum 6 characters")
                                    PasswordRequirementRow(isMet: hasUppercase, text: "At least one uppercase letter")
                                    PasswordRequirementRow(isMet: hasNumber, text: "At least one number")
                                    PasswordRequirementRow(isMet: hasSpecialChar, text: "One special character (!@#$)")
                                }
                                .padding(.horizontal, 10)
                                .padding(.top, 4)
                                
                                DentalInputView(text: $confirmPassword, icon: "checkmark.shield.fill", placeholder: "Confirm Security Key", isSecure: true)
                                
                                PasswordRequirementRow(isMet: passwordsMatch, text: "Passwords match")
                                    .padding(.horizontal, 10)
                            }
                            
                            // Terms & Conditions Checkbox
                            Button(action: { withAnimation { agreeToTerms.toggle() } }) {
                                HStack(alignment: .top, spacing: 12) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 6)
                                            .stroke(agreeToTerms ? Color.dentalCyan : Color.gray.opacity(0.35), lineWidth: 1.5)
                                            .frame(width: 20, height: 20)
                                        
                                        if agreeToTerms {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundColor(.dentalCyan)
                                        }
                                    }
                                    .padding(.top, 1)
                                    
                                    Text("I authorize the processing of my medical data in strict accordance with HIPAA privacy standards and protocol.")
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundColor(.gray.opacity(0.7))
                                        .multilineTextAlignment(.leading)
                                }
                            }
                            .padding(.vertical, 8)
                            
                            // 3. Action Button
                            Button(action: {
                                if !isPasswordFormValid {
                                    alertMessage = "Security Protocol: Please meet all password security requirements."
                                    showAlert = true
                                    return
                                }
                                
                                let patientData = [
                                    "full_name": fullName,
                                    "email": email,
                                    "password": password
                                ]
                                
                                APIService.registerPatient(data: patientData) { result in
                                    DispatchQueue.main.async {
                                        switch result {
                                        case .success(let message):
                                            alertMessage = message
                                            showAlert = true
                                        case .failure(let error):
                                            alertMessage = "Error: \(error)"
                                            showAlert = true
                                        }
                                    }
                                }
                            }) {
                                Text("Finalize Secure Profile")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(
                                        LinearGradient(
                                            colors: (agreeToTerms && isPasswordFormValid) ? [.dentalDarkBlue, .blue] : [.gray.opacity(0.4), .gray.opacity(0.6)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 18))
                                    .shadow(color: (agreeToTerms && isPasswordFormValid) ? .blue.opacity(0.3) : .clear, radius: 15, y: 8)
                            }
                            .alert(isPresented: $showAlert) {
                                Alert(title: Text("Registration"), message: Text(alertMessage), dismissButton: .default(Text("OK")) {
                                    if alertMessage.contains("successfully") {
                                        dismiss()
                                    }
                                })
                            }
                            .disabled(!agreeToTerms || !isPasswordFormValid)
                            .buttonStyle(ScaleButtonStyle())
                        }
                        .padding(26)
                        .background(
                            ZStack {
                                RoundedRectangle(cornerRadius: 32, style: .continuous)
                                    .fill(.white.opacity(0.75))
                                
                                RoundedRectangle(cornerRadius: 32, style: .continuous)
                                    .fill(.ultraThinMaterial)
                                
                                RoundedRectangle(cornerRadius: 32, style: .continuous)
                                    .stroke(
                                        LinearGradient(colors: [.white.opacity(0.6), .clear, .blue.opacity(0.15)], startPoint: .topLeading, endPoint: .bottomTrailing),
                                        lineWidth: 1.5
                                    )
                            }
                        )
                        .shadow(color: Color.black.opacity(0.06), radius: 30, x: 0, y: 15)
                        .padding(.horizontal, 22)
                        
                        // Bottom Spacer
                        Spacer().frame(height: 40)
                    }
                    .padding(.top, 60)
                    .offset(y: animateEntry ? 0 : 40)
                    .opacity(animateEntry ? 1 : 0)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.8)) {
                animateEntry = true
            }
        }
    }
}

// Preview
#Preview {
    CreateAccountView()
}
