import Foundation

enum Niche: String, CaseIterable {
    case all = "all"
    case winter = "winter"
    case family = "family"
    case city = "city"

    var title: String {
        switch self {
        case .all: return "All niches"
        case .winter: return "Winter Value"
        case .family: return "Family Utility"
        case .city: return "City Smart"
        }
    }

    var searchHint: String? {
        switch self {
        case .all: return nil
        case .winter: return "awd heated seats winter tires"
        case .family: return "suv third row safety"
        case .city: return "compact hybrid easy parking"
        }
    }
}

struct SearchResponse: Decodable {
    let page: Int
    let pageSize: Int
    let total: Int
    let items: [Listing]

    enum CodingKeys: String, CodingKey {
        case page
        case pageSize = "page_size"
        case total
        case items
    }
}

struct Listing: Decodable, Identifiable {
    let id: String
    let city: String
    let make: String
    let model: String
    let year: Int
    let price: Int?
    let mileage: Int?
    let drivetrain: String?

    let nicheScores: [String: NicheScore]?

    enum CodingKeys: String, CodingKey {
        case id, city, make, model, year, price, mileage, drivetrain
        case nicheScores = "niche_scores"
    }
}

struct NicheScore: Decodable {
    let label: String
}

struct VinScanPayload: Encodable {
    let imageBase64: String
    let contentType: String

    enum CodingKeys: String, CodingKey {
        case imageBase64 = "image_base64"
        case contentType = "content_type"
    }
}

struct VinScanResponse: Decodable {
    let vin: String
    let make: String?
    let model: String?
    let year: Int?
    let bodyType: String?
    let transmission: String?
    let fuelType: String?
    let drivetrain: String?
    let engineCylinders: Int?
    let engineVolume: Double?

    enum CodingKeys: String, CodingKey {
        case vin, make, model, year, transmission, drivetrain
        case bodyType = "body_type"
        case fuelType = "fuel_type"
        case engineCylinders = "engine_cylinders"
        case engineVolume = "engine_volume"
    }
}

struct SellAssistPayload: Encodable {
    let city: String?
    let make: String
    let model: String
    let year: Int
    let price: Int?
    let mileage: Int?
    let bodyType: String?
    let transmission: String?
    let fuelType: String?
    let drivetrain: String?
    let engineCylinders: Int?
    let engineVolume: Double?
    let condition: String?
    let color: String?
    let title: String?
    let description: String?

    enum CodingKeys: String, CodingKey {
        case city, make, model, year, price, mileage, transmission, drivetrain, condition, color, title, description
        case bodyType = "body_type"
        case fuelType = "fuel_type"
        case engineCylinders = "engine_cylinders"
        case engineVolume = "engine_volume"
    }
}

struct DescriptionFillResponse: Decodable {
    let description: String
}

struct PricePredictionResponse: Decodable {
    let price: Int
}

struct CreateCarPayload: Encodable {
    let city: String
    let make: String
    let model: String
    let year: Int
    let price: Int?
    let mileage: Int?
    let bodyType: String?
    let transmission: String?
    let fuelType: String?
    let drivetrain: String?
    let engineCylinders: Int?
    let engineVolume: Double?
    let condition: String?
    let color: String?
    let title: String?
    let description: String

    enum CodingKeys: String, CodingKey {
        case city, make, model, year, price, mileage, transmission, drivetrain, condition, color, title, description
        case bodyType = "body_type"
        case fuelType = "fuel_type"
        case engineCylinders = "engine_cylinders"
        case engineVolume = "engine_volume"
    }
}

struct ErrorDetail: Decodable {
    let detail: String
}

enum AppError: LocalizedError {
    case message(String)

    var errorDescription: String? {
        switch self {
        case let .message(value): return value
        }
    }
}

extension String {
    var nilIfEmpty: String? {
        trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : self
    }
}
