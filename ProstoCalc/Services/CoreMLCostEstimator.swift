import Foundation

/// This service simulates on-device Core ML cost estimation logic.
/// In a real implementation, this would use a `.mlmodel` file generated from clinical historical data.
class CoreMLCostEstimator {
    
    enum TreatmentComplexity: String, CaseIterable {
        case low = "Low"
        case medium = "Medium"
        case high = "High"
        
        var multiplier: Double {
            switch self {
            case .low: return 0.9
            case .medium: return 1.1
            case .high: return 1.4
            }
        }
    }
    
    enum MaterialType: String, CaseIterable {
        case standard = "Standard"
        case premium = "Premium"
        case biocompatible = "Biocompatible"
        
        var multiplier: Double {
            switch self {
            case .standard: return 1.0
            case .premium: return 1.3
            case .biocompatible: return 1.6
            }
        }
    }
    
    struct EstimationResult {
        let baseCost: Double
        let minRange: Double
        let maxRange: Double
        let confidenceScore: Double
    }
    
    static func estimate(
        treatmentType: String,
        teethCount: Int,
        sessions: Int,
        complexity: TreatmentComplexity,
        material: MaterialType,
        customPricelist: [String: Double] = [:]
    ) -> EstimationResult {
        
        // Industry Standard Base Costs (Fallback)
        let defaultBaseCosts: [String: Double] = [
            "Extraction": 800,
            "Crown": 5500,
            "Implant": 35000,
            "CD": 40000,
            "RPD": 18000,
            "RCT": 4500,
            "FMR": 120000,
            "Scaling": 1200,
            "Filling": 1500
        ]
        
        let base = customPricelist[treatmentType] ?? defaultBaseCosts[treatmentType] ?? 2500.0
        
        // Volume Discount: 5% discount for each additional unit, capped at 25%
        let volumeMultiplier = max(0.75, 1.0 - (Double(teethCount - 1) * 0.05))
        
        // Session Overhead: 8% increase per additional session (clinician time)
        let sessionMultiplier = 1.0 + (Double(sessions - 1) * 0.08)
        
        // Core Logic
        let clinicalBase = base * Double(teethCount) * volumeMultiplier * sessionMultiplier
        let calculatedTotal = clinicalBase * complexity.multiplier * material.multiplier
        
        return EstimationResult(
            baseCost: calculatedTotal,
            minRange: calculatedTotal * 0.96, // Tighter precision for professional level
            maxRange: calculatedTotal * 1.08,
            confidenceScore: 0.94
        )
    }
}
