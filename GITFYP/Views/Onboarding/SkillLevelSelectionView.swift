//
//  SkillLevelSelectionView.swift
//  GITFYP
//

import SwiftUI

struct SkillLevelSelectionView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            stepTitle(
                "Set your skill level",
                subtitle: "The feed balances clarity, complexity, and contribution depth."
            )

            VStack(spacing: 12) {
                ForEach(SkillLevel.allCases) { level in
                    selectionRow(
                        title: level.rawValue,
                        systemImage: icon(for: level),
                        isSelected: viewModel.skillLevel == level
                    ) {
                        viewModel.skillLevel = level
                    }
                }
            }

            Spacer()
        }
        .padding(.top, 28)
    }

    private func icon(for level: SkillLevel) -> String {
        switch level {
        case .beginner: "leaf.fill"
        case .intermediate: "hammer.fill"
        case .advanced: "bolt.fill"
        }
    }
}
