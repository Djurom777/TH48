//
//  NeonTheme.swift
//  TH48
//
//  Created by IGOR on 01/09/2025.
//

import SwiftUI

struct NeonTheme {
    // Background Colors
    static let darkNavyBlack = Color(hex: "#0E0E0E")
    static let deepMidnightBlue = Color(hex: "#101820")
    
    // Primary Colors
    static let vibrantTurquoise = Color(hex: "#00E0C6")
    static let electricRed = Color(hex: "#FF0033")
    static let vividOrange = Color(hex: "#FF6600")
    
    // Accent Colors
    static let metallicGray = Color(hex: "#A0A0A0")
    static let silver = Color(hex: "#C0C0C0")
    
    // Text Colors
    static let primaryText = Color.white
    static let secondaryText = Color(hex: "#B0B0B0")
    
    // Highlight Colors
    static let neonBlue = Color(hex: "#1D7DEB")
    static let emeraldGreen = Color(hex: "#28A809")
    
    // Gradients
    static let backgroundGradient = LinearGradient(
        colors: [darkNavyBlack, vibrantTurquoise.opacity(0.3)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let buttonGradient = LinearGradient(
        colors: [vibrantTurquoise, neonBlue],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    static let accentGradient = LinearGradient(
        colors: [electricRed, vividOrange],
        startPoint: .leading,
        endPoint: .trailing
    )
}

// Color extension for hex support
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// Neon glow effect modifier
struct NeonGlow: ViewModifier {
    let color: Color
    let radius: CGFloat
    
    func body(content: Content) -> some View {
        content
            .shadow(color: color, radius: radius)
            .shadow(color: color, radius: radius * 0.5)
            .shadow(color: color, radius: radius * 0.25)
    }
}

extension View {
    func neonGlow(color: Color = NeonTheme.vibrantTurquoise, radius: CGFloat = 10) -> some View {
        modifier(NeonGlow(color: color, radius: radius))
    }
}