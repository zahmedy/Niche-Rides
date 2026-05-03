import SwiftUI

enum Theme {
    static let brand = Color(red: 0.12, green: 0.63, blue: 0.60)
    static let brandDeep = Color(red: 0.25, green: 0.55, blue: 0.66)

    static let background = LinearGradient(
        colors: [
            Color(red: 0.99, green: 1.0, blue: 1.0),
            Color(red: 0.95, green: 0.98, blue: 0.99),
            Color(red: 0.92, green: 0.96, blue: 0.98)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
