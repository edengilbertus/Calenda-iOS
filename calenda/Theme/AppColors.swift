import SwiftUI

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

enum AppColors {
    // App Background
    static let backgroundCream = Color(hex: 0xF5F0EB)

    // Text
    static let darkText = Color(hex: 0x1E1E1E)
    static let subtleGray = Color(hex: 0x8A8A8A)

    // Navigation Toggle
    static let selectedPill = Color(hex: 0x2C2C2C)
    static let unselectedPill = Color(hex: 0xE8E4DF)

    // Task Card Colors (Today View)
    static let cardGold = Color(hex: 0xD4C07A)
    static let cardSage = Color(hex: 0xA3AE94)

    // Duration Pill
    static let durationPill = Color(hex: 0xE08B8B)

    // Calendar Day Row Backgrounds
    static let dayPurple = Color(hex: 0xCFC5DD)
    static let dayPink = Color(hex: 0xDBAEB8)
    static let dayTeal = Color(hex: 0xAACEC4)
    static let dayYellow = Color(hex: 0xDCD4AA)

    // Event Tags (Calendar View)
    static let tagDark = Color(hex: 0x4A3E5C)
    static let tagMauve = Color(hex: 0x8B7496)
    static let tagOlive = Color(hex: 0x7A9B6D)

    // Month Selector
    static let monthInactive = Color(hex: 0x9B8FAF)
    static let monthActive = Color(hex: 0x3E3252)

    // Avatar placeholders
    static let avatarColor1 = Color(hex: 0xBFAE98)
    static let avatarColor2 = Color(hex: 0xA39483)

    // Misc
    static let cardWhite = Color(hex: 0xFAF8F5)
    static let dividerColor = Color(hex: 0xE0DCD7)
    static let addButtonBg = Color(hex: 0xEAE5E0)

    // Day colors cycle
    static let dayColors: [Color] = [dayPurple, dayPink, dayTeal, dayYellow]

    // Task card color options
    static let taskColorOptions: [Color] = [cardGold, cardSage, dayPurple, dayPink, dayTeal, durationPill]

    // Event tag color options
    static let tagColorOptions: [Color] = [tagDark, tagMauve, tagOlive]
}
