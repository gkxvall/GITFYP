//
//  GoalSelectionView.swift
//  GITFYP
//

import SwiftUI

struct GoalSelectionView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            stepTitle(
                "What are you here for?",
                subtitle: "Your goal changes how projects are ranked."
            )

            VStack(spacing: 12) {
                ForEach(UserGoal.allCases) { goal in
                    selectionRow(
                        title: goal.rawValue,
                        systemImage: icon(for: goal),
                        isSelected: viewModel.goal == goal
                    ) {
                        viewModel.goal = goal
                    }
                }
            }

            Spacer()
        }
        .padding(.top, 28)
    }

    private func icon(for goal: UserGoal) -> String {
        switch goal {
        case .learn: "graduationcap.fill"
        case .contribute: "point.3.connected.trianglepath.dotted"
        case .inspiration: "sparkles"
        case .projectIdeas: "lightbulb.fill"
        case .discoverTools: "wrench.and.screwdriver.fill"
        }
    }
}

@ViewBuilder
func stepTitle(_ title: String, subtitle: String) -> some View {
    VStack(alignment: .leading, spacing: 8) {
        Text(title)
            .font(.title.bold())
            .foregroundStyle(.white)
            .fixedSize(horizontal: false, vertical: true)

        Text(subtitle)
            .font(.subheadline)
            .foregroundStyle(.white.opacity(0.62))
            .fixedSize(horizontal: false, vertical: true)
    }
}

@ViewBuilder
func selectionRow(
    title: String,
    systemImage: String,
    isSelected: Bool,
    action: @escaping () -> Void
) -> some View {
    Button(action: action) {
        HStack(spacing: 14) {
            Image(systemName: systemImage)
                .font(.headline)
                .foregroundStyle(isSelected ? Color.gitBackground : Color.gitAccent)
                .frame(width: 34, height: 34)
                .background(isSelected ? Color.gitAccent : Color.gitAccent.opacity(0.12))
                .clipShape(Circle())

            Text(title)
                .font(.headline)
                .foregroundStyle(.white)

            Spacer()

            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundStyle(isSelected ? Color.gitAccent : Color.white.opacity(0.24))
        }
        .padding(16)
        .background(isSelected ? Color.gitAccent.opacity(0.12) : Color.gitElevated)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(isSelected ? Color.gitAccent.opacity(0.65) : Color.white.opacity(0.07), lineWidth: 1)
        }
    }
    .buttonStyle(.plain)
}
