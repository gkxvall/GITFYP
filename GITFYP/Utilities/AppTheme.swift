//
//  AppTheme.swift
//  GITFYP
//

import SwiftUI

extension Color {
    static let gitBackground = Color(red: 0.035, green: 0.039, blue: 0.055)
    static let gitSurface = Color(red: 0.075, green: 0.083, blue: 0.108)
    static let gitElevated = Color(red: 0.105, green: 0.116, blue: 0.148)
    static let gitAccent = Color(red: 0.29, green: 0.78, blue: 0.56)
    static let gitSecondaryAccent = Color(red: 0.35, green: 0.59, blue: 1.0)
    static let gitWarning = Color(red: 1.0, green: 0.68, blue: 0.25)
    static let gitDanger = Color(red: 1.0, green: 0.36, blue: 0.45)
}

extension LinearGradient {
    static let gitCard = LinearGradient(
        colors: [
            Color.gitElevated.opacity(0.98),
            Color(red: 0.05, green: 0.055, blue: 0.075).opacity(0.98)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let gitGlow = LinearGradient(
        colors: [
            Color.gitAccent.opacity(0.35),
            Color.gitSecondaryAccent.opacity(0.18),
            Color.clear
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
