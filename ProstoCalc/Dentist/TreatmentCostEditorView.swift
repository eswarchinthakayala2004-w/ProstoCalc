import SwiftUI

struct TreatmentCostEditorView: View {
    let dentistId: Int
    @State private var treatments: [[String: Any]] = []
    @State private var isLoading = true
    @State private var isSaving = false
    @Environment(\.dismiss) var dismiss
    
    @State private var showAddSheet = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                DentalBackgroundView(animate: false, isDentist: true)
                    .ignoresSafeArea()
                
                if isLoading {
                    ProgressView("Syncing Master Catalog...")
                        .tint(.teal)
                } else {
                    VStack(spacing: 0) {
                        List {
                            ForEach(treatments.indices, id: \.self) { index in
                                let name = treatments[index]["name"] as? String ?? ""
                                let category = treatments[index]["category"] as? String ?? "GENERAL"
                                let defaultCost = treatments[index]["default_cost"] as? Double ?? 0.0
                                
                                // Robust Custom Cost Binding
                                let costBinding = Binding<Double>(
                                    get: {
                                        if let custom = treatments[index]["custom_cost"] as? Double { return custom }
                                        if let customStr = treatments[index]["custom_cost"] as? String, let d = Double(customStr) { return d }
                                        return defaultCost
                                    },
                                    set: { treatments[index]["custom_cost"] = $0 }
                                )
                                
                                let enabledBinding = Binding<Bool>(
                                    get: { (treatments[index]["is_enabled"] as? Int ?? 1) == 1 },
                                    set: { treatments[index]["is_enabled"] = $0 ? 1 : 0 }
                                )
                                
                                VStack(spacing: 0) {
                                    HStack(alignment: .top, spacing: 12) {
                                        // Info
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(name)
                                                .font(.system(size: 16, weight: .bold))
                                                .foregroundColor(.dentalDarkBlue)
                                            Text(category.uppercased())
                                                .font(.system(size: 10, weight: .black))
                                                .foregroundColor(.teal)
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(Color.teal.opacity(0.1))
                                                .cornerRadius(4)
                                        }
                                        
                                        Spacer()
                                        
                                        // Controls
                                        VStack(alignment: .trailing, spacing: 10) {
                                            HStack(spacing: 5) {
                                                Text("₹")
                                                    .font(.system(size: 14, weight: .medium))
                                                    .foregroundColor(.secondary)
                                                
                                                TextField("0", value: costBinding, format: .number)
                                                    .keyboardType(.decimalPad)
                                                    .multilineTextAlignment(.trailing)
                                                    .font(.system(size: 18, weight: .black, design: .rounded))
                                                    .foregroundColor(.dentalDarkBlue)
                                                    .frame(width: 80)
                                                    .padding(.vertical, 6)
                                                    .padding(.horizontal, 10)
                                                    .background(Color.white)
                                                    .cornerRadius(8)
                                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.2), lineWidth: 1))
                                            }
                                            
                                            Toggle("", isOn: enabledBinding)
                                                .labelsHidden()
                                                .tint(.teal)
                                                .scaleEffect(0.8)
                                        }
                                    }
                                    .padding(16)
                                }
                                .background(Color.white.opacity(0.95))
                                .cornerRadius(16)
                                .shadow(color: .black.opacity(0.04), radius: 5, y: 2)
                                .listRowBackground(Color.white.opacity(0.8))
                                .listRowSeparator(.hidden)
                                .padding(.bottom, 8)
                            }
                            .onDelete { offsets in
                                treatments.remove(atOffsets: offsets)
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                    }
                }
                
                // Floating Action Button for Add
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: { showAddSheet = true }) {
                            Image(systemName: "plus")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(Color.teal)
                                .clipShape(Circle())
                                .shadow(color: .teal.opacity(0.4), radius: 10, y: 5)
                        }
                        .padding(25)
                    }
                }
            }
            .navigationTitle("Treatment Setup")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { dismiss() }
                        .foregroundColor(.primary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        isSaving = true
                        let payload: [String: Any] = [
                            "dentist_id": dentistId,
                            "treatments": treatments.map { t in
                                return [
                                    "treatment_id": t["id"] as? Int ?? 0,
                                    "name": t["name"] as? String ?? "",
                                    "category": t["category"] as? String ?? "",
                                    "custom_cost": t["custom_cost"] ?? t["default_cost"],
                                    "is_enabled": t["is_enabled"] as? Int ?? 1
                                ]
                            }
                        ]
                        
                        APIService.updateTreatmentCosts(data: payload) { result in
                            DispatchQueue.main.async {
                                isSaving = false
                                if case .success = result {
                                    dismiss()
                                }
                            }
                        }
                    }) {
                        if isSaving {
                            ProgressView()
                        } else {
                            Text("Save All").bold()
                        }
                    }
                    .foregroundColor(.teal)
                    .disabled(isSaving)
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddTreatmentView { newTreatment in
                    treatments.append(newTreatment)
                    showAddSheet = false
                }
            }
        }
        .onAppear {
            APIService.getTreatmentCatalog(dentistId: dentistId) { result in
                DispatchQueue.main.async {
                    isLoading = false
                    if case .success(let data) = result {
                        self.treatments = data
                    }
                }
            }
        }
    }
    
    
}

struct AddTreatmentView: View {
    var onAdd: ([String: Any]) -> Void
    @Environment(\.dismiss) var dismiss
    
    @State private var name = ""
    @State private var category = "GENERAL"
    @State private var cost = 0.0
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Details")) {
                    TextField("Treatment Name", text: $name)
                    Picker("Category", selection: $category) {
                        Text("Surgery").tag("SURGERY")
                        Text("Prosthodontics").tag("PROSTHODONTICS")
                        Text("Endodontics").tag("ENDODONTICS")
                        Text("General").tag("GENERAL")
                        Text("Orthodontics").tag("ORTHODONTICS")
                    }
                    TextField("Standard Cost", value: $cost, format: .number)
                        .keyboardType(.decimalPad)
                }
            }
            .navigationTitle("New Treatment")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let new: [String: Any] = [
                            "id": 0, // Flag as new
                            "name": name,
                            "category": category,
                            "default_cost": cost,
                            "custom_cost": cost,
                            "is_enabled": 1
                        ]
                        onAdd(new)
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}
