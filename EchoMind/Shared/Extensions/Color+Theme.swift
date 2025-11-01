//
//  Color+Theme.swift
//  EchoMind
//
//  Created on 2025
//

import SwiftUI

extension Color {
    
    // MARK: - Dark Mode Colors (Primary)
    struct DarkTheme {
        static let primary = Color(hex: "1E1E2E")        // Ana arka plan
        static let secondary = Color(hex: "2A2A3E")      // Kart arka planları
        static let accent = Color(hex: "7C3AED")         // Mor - Ana vurgu rengi
        static let textPrimary = Color(hex: "FFFFFF")    // Ana metin
        static let textSecondary = Color(hex: "A0A0B8")  // İkincil metin
        static let success = Color(hex: "10B981")        // Yeşil - Pozitif duygular
        static let warning = Color(hex: "F59E0B")        // Turuncu - Nötr duygular
        static let error = Color(hex: "EF4444")          // Kırmızı - Negatif duygular
    }
    
    // MARK: - Light Mode Colors
    struct LightTheme {
        static let primary = Color(hex: "FFFFFF")        // Ana arka plan
        static let secondary = Color(hex: "F5F5F7")      // Kart arka planları
        static let accent = Color(hex: "7C3AED")         // Mor - Ana vurgu rengi
        static let textPrimary = Color(hex: "1E1E2E")    // Ana metin
        static let textSecondary = Color(hex: "6B7280")  // İkincil metin
        static let success = Color(hex: "059669")        // Yeşil - Pozitif duygular
        static let warning = Color(hex: "D97706")        // Turuncu - Nötr duygular
        static let error = Color(hex: "DC2626")          // Kırmızı - Negatif duygular
    }
    
    // MARK: - Adaptive Colors (Environment-based)
    // Kullanım: @Environment(\.colorScheme) var colorScheme
    // Color.appBackground(for: colorScheme)
    
    static func appBackground(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? DarkTheme.primary : LightTheme.primary
    }
    
    static func cardBackground(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? DarkTheme.secondary : LightTheme.secondary
    }
    
    static let appAccent = Color(hex: "7C3AED") // Her iki mode'da aynı
    
    static func primaryText(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? DarkTheme.textPrimary : LightTheme.textPrimary
    }
    
    static func secondaryText(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? DarkTheme.textSecondary : LightTheme.textSecondary
    }
    
    static func successColor(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? DarkTheme.success : LightTheme.success
    }
    
    static func warningColor(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? DarkTheme.warning : LightTheme.warning
    }
    
    static func errorColor(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? DarkTheme.error : LightTheme.error
    }
    
    // MARK: - Emotion Colors
    struct Emotion {
        static let happy = Color(hex: "10B981")      // Yeşil
        static let sad = Color(hex: "3B82F6")        // Mavi
        static let anxious = Color(hex: "F59E0B")    // Turuncu
        static let angry = Color(hex: "EF4444")      // Kırmızı
        static let neutral = Color(hex: "6B7280")    // Gri
        static let calm = Color(hex: "8B5CF6")       // Mor
    }
    
    // MARK: - Gradient Colors
    struct Gradients {
        static let primaryGradient = LinearGradient(
            colors: [Color(hex: "7C3AED"), Color(hex: "A78BFA")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        static let successGradient = LinearGradient(
            colors: [Color(hex: "10B981"), Color(hex: "34D399")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        static let warningGradient = LinearGradient(
            colors: [Color(hex: "F59E0B"), Color(hex: "FBBF24")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        static let backgroundGradient = LinearGradient(
            colors: [Color(hex: "1E1E2E"), Color(hex: "2A2A3E")],
            startPoint: .top,
            endPoint: .bottom
        )
    }
    
    // MARK: - Shadow Colors
    struct Shadow {
        static let light = Color.black.opacity(0.1)
        static let medium = Color.black.opacity(0.2)
        static let heavy = Color.black.opacity(0.3)
    }
    
    // MARK: - Helper: Initialize Color from Hex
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
            (a, r, g, b) = (255, 0, 0, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Emotion Color Helper
extension Color {
    static func emotionColor(for emotion: String) -> Color {
        switch emotion.lowercased() {
        case "happy":
            return Emotion.happy
        case "sad":
            return Emotion.sad
        case "anxious":
            return Emotion.anxious
        case "angry":
            return Emotion.angry
        case "neutral":
            return Emotion.neutral
        case "calm":
            return Emotion.calm
        default:
            return Emotion.neutral
        }
    }
    
    static func emotionColor(forScore score: Double) -> Color {
        if score >= 0.6 {
            return Emotion.happy
        } else if score >= 0.4 {
            return Emotion.neutral
        } else {
            return Emotion.sad
        }
    }
}
