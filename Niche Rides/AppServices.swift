import Foundation

final class AuthStore {
    static let shared = AuthStore()
    private let key = "nicherides_access_token"

    var token: String? {
        UserDefaults.standard.string(forKey: key)
    }

    func save(token: String) {
        UserDefaults.standard.set(token, forKey: key)
    }

    func clear() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}

final class APIClient {
    static let shared = APIClient()
    private let baseURL = URL(string: "https://nicherides.com")!

    func searchCars(
        query: String? = nil,
        priceMax: Int? = nil,
        mileageMax: Int? = nil,
        pageSize: Int = 20
    ) async throws -> SearchResponse {
        var components = URLComponents(url: baseURL.appending(path: "/v1/search/cars"), resolvingAgainstBaseURL: false)!
        var items: [URLQueryItem] = [URLQueryItem(name: "page_size", value: String(pageSize))]

        if let query, !query.isEmpty { items.append(.init(name: "q", value: query)) }
        if let priceMax { items.append(.init(name: "price_max", value: String(priceMax))) }
        if let mileageMax { items.append(.init(name: "mileage_max", value: String(mileageMax))) }

        components.queryItems = items
        return try await send(URLRequest(url: components.url!))
    }

    func searchCarsAdvanced(
        query: String? = nil,
        city: String? = nil,
        make: String? = nil,
        model: String? = nil,
        fuelType: String? = nil,
        drivetrain: String? = nil,
        bodyType: String? = nil,
        sort: String = "newest"
    ) async throws -> SearchResponse {
        var components = URLComponents(url: baseURL.appending(path: "/v1/search/cars"), resolvingAgainstBaseURL: false)!
        var items: [URLQueryItem] = []

        if let query { items.append(.init(name: "q", value: query)) }
        if let city { items.append(.init(name: "city", value: city)) }
        if let make { items.append(.init(name: "make", value: make)) }
        if let model { items.append(.init(name: "model", value: model)) }
        if let fuelType { items.append(.init(name: "fuel_type", value: fuelType)) }
        if let drivetrain { items.append(.init(name: "drivetrain", value: drivetrain)) }
        if let bodyType { items.append(.init(name: "body_type", value: bodyType)) }
        items.append(.init(name: "sort", value: sort))

        components.queryItems = items
        return try await send(URLRequest(url: components.url!))
    }

    func decodeVIN(vin: String) async throws -> VinScanResponse {
        var request = authedJSONRequest(path: "/v1/cars/vin/decode", method: "POST")
        request.httpBody = try JSONEncoder().encode(["vin": vin])
        return try await send(request)
    }

    func scanVIN(imageData: Data, contentType: String) async throws -> VinScanResponse {
        var request = authedJSONRequest(path: "/v1/cars/vin/scan", method: "POST")
        request.httpBody = try JSONEncoder().encode(VinScanPayload(imageBase64: imageData.base64EncodedString(), contentType: contentType))
        return try await send(request)
    }

    func fillDescription(payload: SellAssistPayload) async throws -> DescriptionFillResponse {
        var request = authedJSONRequest(path: "/v1/cars/description/fill", method: "POST")
        request.httpBody = try JSONEncoder().encode(payload)
        return try await send(request)
    }

    func predictPrice(payload: SellAssistPayload) async throws -> PricePredictionResponse {
        var request = authedJSONRequest(path: "/v1/cars/price/predict", method: "POST")
        request.httpBody = try JSONEncoder().encode(payload)
        return try await send(request)
    }

    func createCar(payload: CreateCarPayload) async throws -> Listing {
        var request = authedJSONRequest(path: "/v1/cars", method: "POST")
        request.httpBody = try JSONEncoder().encode(payload)
        return try await send(request)
    }

    private func authedJSONRequest(path: String, method: String) -> URLRequest {
        var request = URLRequest(url: baseURL.appending(path: path))
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = AuthStore.shared.token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return request
    }

    private func send<T: Decodable>(_ request: URLRequest) async throws -> T {
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw AppError.message("Invalid response") }
        guard (200...299).contains(http.statusCode) else {
            if let detail = try? JSONDecoder().decode(ErrorDetail.self, from: data), !detail.detail.isEmpty {
                throw AppError.message(detail.detail)
            }
            throw AppError.message("Request failed with status \(http.statusCode)")
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
}
