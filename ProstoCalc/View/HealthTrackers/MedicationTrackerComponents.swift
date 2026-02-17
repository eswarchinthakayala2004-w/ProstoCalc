import SwiftUI

struct ClinicalMedicationCard: View {
    let medication: MedicationTrackerView.MedicationUIModel
    let onLog: (String) -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(Color(hex: medication.colorTag).opacity(0.1))
                        .frame(width: 48, height: 48)
                    Image(systemName: "pills.fill")
                        .foregroundColor(Color(hex: medication.colorTag))
                        .font(.system(size: 20))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(medication.name)
                        .font(.system(size: 17, weight: .bold))
                    Text("\(medication.dosage) • \(medication.freq)")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                    
                    if let scheduled = medication.scheduledTime {
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                                .font(.caption2)
                            Text("Scheduled: \(scheduled.prefix(5))")
                                .font(.caption2).bold()
                        }
                        .foregroundColor(.blue.opacity(0.8))
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.gray.opacity(0.3))
            }
            .padding(16)
            
            // Actual Taken Comparison
            let lastTakenLog = medication.logs.first { ($0["status"] as? String) == "taken" }
            if let actual = lastTakenLog?["actual_take_time"] as? String {
                HStack {
                    Text("Last taken at \(formatActualTime(actual)) today")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.green)
                    Spacer()
                    if let scheduled = medication.scheduledTime {
                        Text("Punctuality: \(calculatePunctuality(scheduled: scheduled, actual: actual))")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }
        }
        .background(Color.white.opacity(0.9))
        .cornerRadius(18)
        .shadow(color: Color.black.opacity(0.02), radius: 8, x: 0, y: 4)
    }
    
    func formatActualTime(_ timeStr: String) -> String {
        return ClinicalTimeFormatter.format(timeStr)
    }
    
    func calculatePunctuality(scheduled: String, actual: String) -> String {
        let sTime = ClinicalTimeFormatter.format(scheduled)
        let aTime = ClinicalTimeFormatter.format(actual)
        if sTime == aTime { return "On Time" }
        return "Delayed"
    }
}
