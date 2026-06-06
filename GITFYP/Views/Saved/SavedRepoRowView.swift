//
//  SavedRepoRowView.swift
//  GITFYP
//

import SwiftUI

struct SavedRepoRowView: View {
    let repository: SavedRepository
    let openAction: () -> Void
    let removeAction: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(repository.fullName)
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.82)

                    Text(repository.descriptionText ?? "No description provided.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.62))
                        .lineLimit(3)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                Button(action: removeAction) {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.bold))
                        .frame(width: 32, height: 32)
                        .background(Color.white.opacity(0.07))
                        .foregroundStyle(.white.opacity(0.78))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 8) {
                if let language = repository.language {
                    Label(language, systemImage: "chevron.left.forwardslash.chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Color.gitAccent)
                }

                Label(repository.stargazersCount.formatted(), systemImage: "star.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white.opacity(0.72))

                Spacer()

                Button(action: openAction) {
                    Image(systemName: "arrow.up.right")
                        .font(.caption.weight(.bold))
                        .frame(width: 34, height: 34)
                        .background(Color.gitAccent)
                        .foregroundStyle(Color.gitBackground)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }

            if !repository.topics.isEmpty {
                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        ForEach(repository.topics.prefix(6), id: \.self) { topic in
                            Text(topic)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.75))
                                .padding(.horizontal, 9)
                                .padding(.vertical, 6)
                                .background(Color.white.opacity(0.07))
                                .clipShape(Capsule())
                        }
                    }
                }
                .scrollIndicators(.hidden)
            }
        }
        .padding(16)
        .background(Color.gitSurface)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.white.opacity(0.07), lineWidth: 1)
        }
    }
}
