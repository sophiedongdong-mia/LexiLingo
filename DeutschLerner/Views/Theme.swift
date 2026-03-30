import SwiftUI

/// Obsidian + Ivory dual-theme system for DeutschLerner
enum Theme {
    static var current: AppTheme = .purple

    // MARK: - Background colors
    static var bg: Color {
        switch current {
        case .purple: Color(hex: 0x1E1E2E)
        case .ivory:    Color(hex: 0xFAF8F5)
        }
    }
    static var bgSecondary: Color {
        switch current {
        case .purple: Color(hex: 0x262637)
        case .ivory:    Color(hex: 0xF0EDE8)
        }
    }
    static var bgTertiary: Color {
        switch current {
        case .purple: Color(hex: 0x2E2E42)
        case .ivory:    Color(hex: 0xE8E4DD)
        }
    }
    static var bgCard: Color {
        switch current {
        case .purple: Color(hex: 0x313147)
        case .ivory:    Color.white
        }
    }

    // MARK: - Accent colors
    static var accent: Color {
        switch current {
        case .purple: Color(hex: 0x8B5CF6)
        case .ivory:    Color(hex: 0x7C3AED)
        }
    }
    static var accentLight: Color {
        switch current {
        case .purple: Color(hex: 0xA78BFA)
        case .ivory:    Color(hex: 0x8B5CF6)
        }
    }
    static var accentSubtle: Color {
        switch current {
        case .purple: Color(hex: 0x8B5CF6).opacity(0.15)
        case .ivory:    Color(hex: 0x7C3AED).opacity(0.10)
        }
    }

    // MARK: - Semantic colors
    static var success: Color {
        switch current {
        case .purple: Color(hex: 0x34D399)
        case .ivory:    Color(hex: 0x059669)
        }
    }
    static var danger: Color {
        switch current {
        case .purple: Color(hex: 0xF87171)
        case .ivory:    Color(hex: 0xDC2626)
        }
    }
    static var warning: Color {
        switch current {
        case .purple: Color(hex: 0xFBBF24)
        case .ivory:    Color(hex: 0xD97706)
        }
    }
    static var info: Color {
        switch current {
        case .purple: Color(hex: 0x60A5FA)
        case .ivory:    Color(hex: 0x2563EB)
        }
    }
    static var highlight: Color {
        switch current {
        case .purple: Color(hex: 0xC084FC)
        case .ivory:    Color(hex: 0x9333EA)
        }
    }

    // MARK: - Text colors
    static var textPrimary: Color {
        switch current {
        case .purple: Color(hex: 0xE2E2F0)
        case .ivory:    Color(hex: 0x1A1A2E)
        }
    }
    static var textSecondary: Color {
        switch current {
        case .purple: Color(hex: 0x9CA3BF)
        case .ivory:    Color(hex: 0x6B7280)
        }
    }
    static var textTertiary: Color {
        switch current {
        case .purple: Color(hex: 0x6B7280)
        case .ivory:    Color(hex: 0x9CA3AF)
        }
    }

    // MARK: - Border / separator
    static var border: Color {
        switch current {
        case .purple: Color(hex: 0x3E3E56)
        case .ivory:    Color(hex: 0xD1CFC9)
        }
    }
    static var separator: Color {
        switch current {
        case .purple: Color(hex: 0x3E3E56).opacity(0.6)
        case .ivory:    Color(hex: 0xD1CFC9).opacity(0.6)
        }
    }
}

extension Color {
    init(hex: UInt, opacity: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}
