import SwiftUI

struct PatientLoginView: View {
    // MARK: - State Properties
    @State private var email = ""
    @State private var password = ""
    @State private var animateEntry = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var isLoggedIn = false 
    @State private var currentPatientID: Int = 0
    @State private var activePatientID: PatientIDWrapper?
    @AppStorage("patient_id") var patientID: Int = 0
    @State private var navigationDestination: Destination?
    
    enum Destination {
        case location
        case dashboard
    }
    
    @Environment(\.dismiss) var dismiss // To handle custom back button
    @State private var showForgotPassword = false
    
    struct PatientIDWrapper: Identifiable {
        let id: Int
    }
    
    var body: some View {
        ZStack {
            // 1. Theme Background
            DentalBackgroundView(animate: true)
            
            // 2. Main Content
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // MARK: - Custom Navigation Bar
                    HStack {
                        Button(action: { dismiss() }) {
                            HStack(spacing: 6) {
                                Image(systemName: "arrow.left")
                                Text("Gateway")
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
                    
                    Spacer().frame(height: 40)
                    
                    // MARK: - Main Content Card
                    VStack(spacing: 30) {
                        
                        // 1. Icon / Header (Refined for Future Tech look)
                        VStack(spacing: 20) {
                            ZStack {
                                // Tech-ring behind icon
                                Circle()
                                    .stroke(AngularGradient(colors: [.blue, .cyan, .blue], center: .center), lineWidth: 1)
                                    .frame(width: 90, height: 90)
                                    .opacity(0.3)
                                
                                Circle()
                                    .fill(Color.blue.opacity(0.05))
                                    .frame(width: 75, height: 75)
                                
                                Image(systemName: "person.crop.circle.badge.checkmark")
                                    .font(.system(size: 36, weight: .light))
                                    .foregroundStyle(
                                        LinearGradient(colors: [.blue, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing)
                                    )
                                    .shadow(color: .blue.opacity(0.4), radius: 8)
                            }
                            
                            VStack(spacing: 8) {
                                Text("Patient Portal")
                                    .font(.system(size: 32, weight: .bold, design: .rounded))
                                    .foregroundColor(.dentalDarkBlue)
                                
                                Text("Synchronize your clinical history and diagnostics via secure AI gateway.")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.gray.opacity(0.8))
                                    .multilineTextAlignment(.center)
                                    .lineSpacing(4)
                                    .padding(.horizontal, 10)
                            }
                        }
                        
                        // 2. Input Fields
                        VStack(spacing: 16) {
                            DentalInputView(
                                text: $email,
                                icon: "envelope.fill",
                                placeholder: "Email Address",
                                isSecure: false,
                                keyboardType: .emailAddress,
                                autocapitalization: .never
                            )
                            
                            DentalInputView(
                                text: $password,
                                icon: "lock.fill",
                                placeholder: "Password",
                                isSecure: true,
                                showFaceID: true
                            )
                            
                            // Forgot Password Link
                            HStack {
                                Spacer()
                                Button(action: { showForgotPassword = true }) {
                                    HStack(spacing: 4) {
                                        Image(systemName: "key.viewfinder")
                                        Text("Recovery Access?")
                                    }
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.dentalDarkBlue.opacity(0.6))
                                }
                                .padding(.top, 4)
                            }
                        }
                        
                        // 3. Login Action
                        Button(action: {
                            // Basic complexity check before sending to server
                            let passwordRegex = "^(?=.*[A-Z])(?=.*[0-9])(?=.*[!@#$%^&*()_+\\-=\\[\\]{};':\"\\\\|,.<>\\/?]).{6,}$"
                            let isValid = NSPredicate(format: "SELF MATCHES %@", passwordRegex).evaluate(with: password)
                            
                            if !isValid {
                                alertMessage = "Security Protocol: Password must be at least 6 chars, with 1 uppercase, 1 number, and 1 special char."
                                showAlert = true
                                return
                            }
                            
                            let patientData = [
                                "email": email.lowercased().trimmingCharacters(in: .whitespacesAndNewlines),
                                "password": password
                            ]
                            
                            APIService.loginPatient(data: patientData) { result in
                                DispatchQueue.main.async {
                                     switch result {
                                     case .success(let (_, userData)):
                                         if let user = userData, let idVal = user["id"] {
                                             let idInt: Int
                                             if let i = idVal as? Int {
                                                 idInt = i
                                             } else if let s = idVal as? String, let i = Int(s) {
                                                 idInt = i
                                             } else {
                                                 idInt = 0
                                             }
                                             
                                             let latVal = user["latitude"]
                                             let latStr = String(describing: latVal ?? "")
                                             
                                             currentPatientID = idInt
                                             self.patientID = idInt // Persist for sheets
                                             let wrapper = PatientIDWrapper(id: idInt)
                                             
                                             if !latStr.isEmpty && latStr != "0.0" && latStr != "0" {
                                                 navigationDestination = .dashboard
                                             } else {
                                                 navigationDestination = .location
                                             }
                                             activePatientID = wrapper
                                         }
                                         
                                     case .failure(let error):
                                         alertMessage = "Login Failed: \(error.localizedDescription)"
                                         showAlert = true
                                     }
                                }
                            }
                        }) {
                            Text("Establish Connection")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(
                                    LinearGradient(
                                        colors: [.dentalDarkBlue, .blue],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 18))
                                .shadow(color: .blue.opacity(0.3), radius: 15, y: 8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18)
                                        .stroke(.white.opacity(0.2), lineWidth: 1)
                                )
                        }
                        .buttonStyle(ScaleButtonStyle())
                        .alert(isPresented: $showAlert) {
                            Alert(title: Text("Login Failed"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
                        }
                        .fullScreenCover(item: $activePatientID) { wrapper in
                            Group {
                                if navigationDestination == .location {
                                    PatientLocationPermissionView(patientId: wrapper.id, onLogout: {
                                        activePatientID = nil
                                        dismiss()
                                    }, onComplete: {
                                        navigationDestination = .dashboard
                                        // Trigger a minor state refresh if needed, 
                                        // or just let the view switch since wrapper.id is same
                                    })
                                } else {
                                    PatientDashboardView(patientId: wrapper.id, onLogout: {
                                        ExerciseService.shared.clearData()
                                        activePatientID = nil
                                        dismiss()
                                    })
                                }
                            }
                        }
                        .sheet(isPresented: $showForgotPassword) {
                            NavigationView {
                                ForgotPasswordRequestView(viewModel: ForgotPasswordViewModel())
                            }
                        }
                        
                        // 4. Biometric Divider
                        HStack(spacing: 15) {
                            Rectangle().fill(LinearGradient(colors: [.clear, .gray.opacity(0.2)], startPoint: .leading, endPoint: .trailing)).frame(height: 1)
                            Text("PROTOCOL")
                                .font(.system(size: 9, weight: .black))
                                .foregroundColor(.gray.opacity(0.4))
                                .tracking(2)
                            Rectangle().fill(LinearGradient(colors: [.gray.opacity(0.2), .clear], startPoint: .leading, endPoint: .trailing)).frame(height: 1)
                        }
                        
                        // 5. Create Account Link
                        HStack(spacing: 4) {
                            Text("No profile identified?")
                                .foregroundColor(.secondary)
                            
                            NavigationLink(destination: CreateAccountView()) {
                                Text("Register Account")
                                    .fontWeight(.bold)
                                    .foregroundColor(.blue)
                            }
                        }
                        .font(.system(size: 14))
                    }
                    .padding(30)
                    .background(
                        ZStack {
                            RoundedRectangle(cornerRadius: 32, style: .continuous)
                                .fill(.white.opacity(0.7))
                            
                            RoundedRectangle(cornerRadius: 32, style: .continuous)
                                .fill(.ultraThinMaterial)
                            
                            // Subtle inner border
                            RoundedRectangle(cornerRadius: 32, style: .continuous)
                                .stroke(
                                    LinearGradient(colors: [.white.opacity(0.5), .clear, .blue.opacity(0.1)], startPoint: .topLeading, endPoint: .bottomTrailing),
                                    lineWidth: 1.5
                                )
                        }
                    )
                    .shadow(color: .black.opacity(0.06), radius: 30, x: 0, y: 15)
                    .padding(.horizontal, 22)
                    .offset(y: animateEntry ? 0 : 40)
                    .opacity(animateEntry ? 1 : 0)
                    
                    Spacer().frame(height: 40)
                    
                    // Footer
                    VStack(spacing: 4) {
                        HStack(spacing: 6) {
                            Image(systemName: "lock.shield.fill")
                            Text("AES-256 CORE ENCRYPTION")
                        }
                        .font(.system(size: 9, weight: .black))
                        .tracking(1)
                        .foregroundColor(.gray.opacity(0.4))
                    }
                    .padding(.bottom, 20)
                }
                .padding(.top, 60)
            }
        }
        .navigationBarHidden(true) // We use our custom back button
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                animateEntry = true
            }
        }
    }
}




// Preview
#Preview {
    PatientLoginView()
}
