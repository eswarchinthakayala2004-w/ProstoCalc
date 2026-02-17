import SwiftUI

struct DentistSettingsView: View {
    var dentistId: Int
    @State private var acceptRequests = true
    @State private var isVisible = true
    @State private var consultationMode: ConsultationMode = .full
    @State private var isLoading = false
    @State private var message: String?
    
    enum ConsultationMode: String, CaseIterable, Identifiable {
        case full = "FULL"
        case calculationOnly = "CALCULATION_ONLY"
        var id: String { self.rawValue }
        var displayName: String {
            self == .full ? "Full Consultation Mode" : "Calculation & Prediction Only"
        }
    }
    
    var body: some View {
        Form {
            Section(header: Text("Patient Discovery")) {
                Toggle("Visible to Patients", isOn: $isVisible)
                    .tint(.cyan)
                
                Toggle("Accept New Requests", isOn: $acceptRequests)
                    .tint(.cyan)
                    .disabled(!isVisible)
            }
            
            Section(header: Text("Practice Mode")) {
                Picker("Consultation Mode", selection: $consultationMode) {
                    ForEach(ConsultationMode.allCases) { mode in
                        Text(mode.displayName).tag(mode)
                    }
                }
                
                if consultationMode == .calculationOnly {
                    Text("In this mode, you will use AI tools for your own workflow. Patients will not be able to find or request consultations.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Section {
                Button(action: saveSettings) {
                    if isLoading {
                        ProgressView()
                    } else {
                        Text("Save Settings")
                            .bold()
                            .frame(maxWidth: .infinity)
                            .foregroundColor(.white)
                    }
                }
                .listRowBackground(Color.cyan)
            }
            
            if let msg = message {
                Section {
                    Text(msg)
                        .foregroundColor(msg.contains("Error") ? .red : .green)
                        .font(.footnote)
                }
            }
        }
        .navigationTitle("Dentist Settings")
        .onAppear(perform: loadSettings)
    }
    
    private func loadSettings() {
        isLoading = true
        APIService.getDentistSettings(dentistId: dentistId) { result in
            DispatchQueue.main.async {
                isLoading = false
                switch result {
                case .success(let data):
                    self.acceptRequests = data["accept_patient_requests"] as? Bool ?? true
                    self.isVisible = data["visible_to_patients"] as? Bool ?? true
                    if let modeStr = data["consultation_mode"] as? String {
                        self.consultationMode = ConsultationMode(rawValue: modeStr) ?? .full
                    }
                case .failure(let error):
                    self.message = "Error: \(error.localizedDescription)"
                }
            }
        }
    }
    
    private func saveSettings() {
        isLoading = true
        let data: [String: Any] = [
            "dentist_id": dentistId,
            "accept_patient_requests": acceptRequests,
            "visible_to_patients": isVisible,
            "consultation_mode": consultationMode.rawValue
        ]
        
        APIService.saveDentistSettings(data: data) { result in
            DispatchQueue.main.async {
                isLoading = false
                switch result {
                case .success(let msg):
                    self.message = msg
                case .failure(let error):
                    self.message = "Error: \(error.localizedDescription)"
                }
            }
        }
    }
}

struct DentistSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            DentistSettingsView(dentistId: 1)
        }
    }
}
