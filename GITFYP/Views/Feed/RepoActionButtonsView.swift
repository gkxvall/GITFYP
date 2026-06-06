//
//  RepoActionButtonsView.swift
//  GITFYP
//

import SwiftUI

struct RepoActionButtonsView: View {
    let onSave: () -> Void
    let onSkip: () -> Void
    let onOpen: () -> Void
    let onMoreLikeThis: () -> Void
    let onNotInterested: () -> Void
    let onDetails: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            actionButton("bookmark.fill", title: "Save", color: .gitAccent, action: onSave)
            actionButton("arrow.up.right", title: "Open", color: .gitSecondaryAccent, action: onOpen)
            actionButton("hand.thumbsup.fill", title: "More", color: .white, action: onMoreLikeThis)
            actionButton("hand.thumbsdown.fill", title: "Less", color: .gitWarning, action: onNotInterested)
            actionButton("forward.fill", title: "Skip", color: .white.opacity(0.78), action: onSkip)
            actionButton("info", title: "Info", color: .white.opacity(0.78), action: onDetails)
        }
    }

    private func actionButton(
        _ systemImage: String,
        title: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: systemImage)
                    .font(.system(size: 19, weight: .bold))
                    .frame(width: 48, height: 48)
                    .background(.ultraThinMaterial)
                    .foregroundStyle(color)
                    .clipShape(Circle())

                Text(title)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.white.opacity(0.72))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(width: 58)
        }
        .buttonStyle(.plain)
    }
}
