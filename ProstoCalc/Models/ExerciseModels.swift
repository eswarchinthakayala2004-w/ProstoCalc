import Foundation

struct Exercise: Identifiable, Codable {
    let id: Int
    let name: String
    let instruction: String
    let durationSeconds: Int
    let reps: Int
    let iconName: String
    
    enum CodingKeys: String, CodingKey {
        case id, name, instruction, reps
        case durationSeconds = "duration_seconds"
        case iconName = "icon_name"
    }
}

struct ExerciseProgress: Codable {
    let completedCount: Int
    let totalExercises: Int
    let completionRate: Double
    let completedIds: [Int]
    let currentOpening: Double
    let improvement: Double
    let streak: Int
}

struct ExerciseSettings: Codable {
    var userId: Int?
    var morningReminder: Bool
    var eveningReminder: Bool
    var smartReminders: Bool
    var morningTime: String
    var eveningTime: String
    
    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case morningReminder = "morning_reminder"
        case eveningReminder = "evening_reminder"
        case smartReminders = "smart_reminders"
        case morningTime = "morning_time"
        case eveningTime = "evening_time"
    }
}

struct ComplianceDay: Identifiable, Codable {
    var id: String { day }
    let day: String
    let percentage: Double
}

struct AIInsight: Identifiable, Codable {
    var id: Int?
    let analysis: String
    let improvement: String
    let precautions: String
    var createdAt: String?
    
    enum CodingKeys: String, CodingKey {
        case id, analysis, improvement, precautions
        case createdAt = "created_at"
    }
}
