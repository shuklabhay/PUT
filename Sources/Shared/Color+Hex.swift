import AppKit
import SwiftUI

extension Color {
    init(hex: String) {
        let normalized: String = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        guard normalized.count == 6, let value: UInt64 = UInt64(normalized, radix: 16) else {
            preconditionFailure("Invalid hex color: \(hex)")
        }

        self.init(
            .sRGB,
            red: Double((value & 0xFF0000) >> 16) / 255,
            green: Double((value & 0x00FF00) >> 8) / 255,
            blue: Double(value & 0x0000FF) / 255,
            opacity: 1,
        )
    }

    func hexString() -> String {
        let resolved: NSColor = NSColor(self).usingColorSpace(.sRGB) ?? NSColor.black
        let red: Int = Int(round(resolved.redComponent * 255))
        let green: Int = Int(round(resolved.greenComponent * 255))
        let blue: Int = Int(round(resolved.blueComponent * 255))
        return String(format: "%02X%02X%02X", red, green, blue)
    }
}
