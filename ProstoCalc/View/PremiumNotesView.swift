import SwiftUI

struct PremiumNotesView: View {
    let requestId: Int
    @Binding var notes: String
    @Environment(\.dismiss) var dismiss
    @State private var isSaving = false
    
    var body: some View {
        ZStack {
            DentalBackgroundView(animate: false, isDentist: true)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("CLINICAL CASE NOTES")
                            .font(.system(size: 10, weight: .black))
                            .tracking(1.5)
                            .foregroundColor(.teal)
                        Text("Request #\(requestId)")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.dentalDarkBlue)
                    }
                    Spacer()
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.gray.opacity(0.3))
                    }
                }
                .padding(25)
                .background(Color.white.opacity(0.8))
                
                // Editor Area
                VStack(alignment: .leading, spacing: 15) {
                    HStack {
                        Label("OBSERVATIONS", systemImage: "eye.fill")
                            .font(.system(size: 12, weight: .black))
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("\(notes.count) characters")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.gray.opacity(0.5))
                    }
                    
                    TextEditor(text: $notes)
                        .font(.system(size: 16, weight: .medium))
                        .lineSpacing(6)
                        .padding(15)
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.02), radius: 10, y: 5)
                }
                .padding(25)
                
                // Footer
                VStack(spacing: 20) {
                    Text("Case notes are encrypted and only visible to authorized clinical nodes.")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                    
                    Button(action: saveNotes) {
                        HStack {
                            if isSaving {
                                ProgressView().tint(.white)
                            } else {
                                Image(systemName: "checkmark.shield.fill")
                                Text("Commit to Clinical Record")
                            }
                        }
                        .font(.system(size: 16, weight: .black))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(LinearGradient(colors: [.teal, .dentalDarkBlue], startPoint: .leading, endPoint: .trailing))
                        .cornerRadius(18)
                        .shadow(color: .teal.opacity(0.3), radius: 10, y: 5)
                    }
                    .disabled(isSaving)
                }
                .padding(25)
                .background(Color.white.opacity(0.9))
            }
        }
    }
    
    private func saveNotes() {
        isSaving = true
        APIService.savePlanNotes(requestId: requestId, notes: notes) { result in
            DispatchQueue.main.async {
                isSaving = false
                if case .success = result {
                    dismiss()
                } else if case .failure(let error) = result {
                    print("Save Error: \(error.localizedDescription)")
                }
            }
        }
    }
}
