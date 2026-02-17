import Foundation
import CoreLocation

struct Clinic: Identifiable, Codable {
    let id: Int
    let clinicName: String
    let dentistName: String
    let specialization: String?
    let address: String
    let city: String
    let latitude: Double
    let longitude: Double
    let phone: String?
    
    // Computed property for MapKit
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    // Helper for distance display (will be set by ViewModel)
    var distance: Double?
    var travelTime: Double? // in minutes
    
    enum CodingKeys: String, CodingKey {
        case id
        case clinicName = "clinic_name"
        case dentistName = "full_name"
        case specialization
        case address = "clinic_address"
        case city = "clinic_city"
        case latitude
        case longitude
        case phone = "clinic_phone"
    }
}
