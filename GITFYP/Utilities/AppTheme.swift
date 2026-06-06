//
//  AppTheme.swift
//  GITFYP
//

import SwiftUI

extension Color {
    static let gitBackground = Color(red: 0.051, green: 0.067, blue: 0.090)
    static let gitSurface = Color(red: 0.086, green: 0.106, blue: 0.137)
    static let gitElevated = Color(red: 0.125, green: 0.153, blue: 0.192)
    static let gitBorder = Color(red: 0.188, green: 0.216, blue: 0.263)
    static let gitMutedText = Color(red: 0.545, green: 0.596, blue: 0.659)
    static let gitAccent = Color(red: 0.176, green: 0.439, blue: 0.753)
    static let gitSuccess = Color(red: 0.235, green: 0.647, blue: 0.361)
    static let gitSecondaryAccent = Color.gitAccent
    static let gitWarning = Color(red: 0.824, green: 0.584, blue: 0.227)
    static let gitDanger = Color(red: 0.973, green: 0.341, blue: 0.325)
}

extension LinearGradient {
    static let gitCard = LinearGradient(
        colors: [
            Color.gitSurface,
            Color.gitSurface
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let gitGlow = LinearGradient(
        colors: [
            Color.gitBackground,
            Color.gitBackground,
            Color.clear
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
