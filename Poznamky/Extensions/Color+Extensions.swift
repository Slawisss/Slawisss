import SwiftUI

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r, g, b: UInt64
        switch cleaned.count {
        case 6:
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (142, 142, 147)
        }
        self.init(red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255)
    }

    static let paletteOptions: [String] = [
        "#FF3B30", "#FF9F0A", "#FFD60A", "#34C759",
        "#0A84FF", "#5E5CE6", "#AF52DE", "#FF375F",
        "#8E8E93", "#00C7BE"
    ]
}
