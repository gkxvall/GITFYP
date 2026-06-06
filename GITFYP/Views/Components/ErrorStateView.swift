//
//  ErrorStateView.swift
//  GITFYP
//

import SwiftUI

struct ErrorStateView: View {
    let title: String
    let message: String
    var buttonTitle: String = "Try Again"
    let action: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 40, weight: .semibold))
                .foregroundStyle(Color.gitWarning)

            VStack(spacing: 8) {
                Text(title)
                    .font(.title3.bold())
                    .foregroundStyle(.white)

                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.62))
                    .multilineTextAlignment(.center)
            }

            Button(action: action) {
                Label(buttonTitle, systemImage: "arrow.clockwise")
                    .font(.subheadline.weight(.bold))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(Color.gitAccent)
                    .foregroundStyle(Color.gitBackground)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(28)
    }
}
