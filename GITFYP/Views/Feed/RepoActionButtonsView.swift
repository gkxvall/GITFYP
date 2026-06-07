//
//  RepoActionButtonsView.swift
//  GITFYP
//

import SwiftUI

struct RepoActionButtonsView: View {
    let isSaved: Bool
    let onSave: () -> Void
    let onComment: () -> Void
    let onOpen: () -> Void
    let onShare: () -> Void
    let onRecommendationInfo: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            actionButton(
                title: "Save",
                systemImage: isSaved ? "bookmark.fill" : "bookmark",
                tint: isSaved ? .gitSuccess : .gitMutedText,
                action: onSave
            )

            Spacer(minLength: 10)

            actionButton(title: "Comment", systemImage: "bubble.right", tint: .gitMutedText, action: onComment)

            Spacer(minLength: 10)

            actionButton(title: "Open", systemImage: "arrow.up.right.square", tint: .gitMutedText, action: onOpen)

            Spacer(minLength: 10)

            actionButton(title: "Share", systemImage: "square.and.arrow.up", tint: .gitMutedText, action: onShare)

            Spacer(minLength: 10)

            actionButton(title: "Why this repo", systemImage: "questionmark.circle", tint: .gitMutedText, action: onRecommendationInfo)
        }
        .padding(.top, 4)
        .accessibilityElement(children: .contain)
    }

    private func actionButton(
        title: String,
        systemImage: String,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .regular))
                .frame(width: 38, height: 30)
            .foregroundStyle(tint)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}
