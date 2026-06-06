//
//  RepoDetailView.swift
//  GITFYP
//

import SwiftUI

struct RepoDetailView: View {
    let recommendation: RecommendedRepository
    let openAction: () -> Void

    private var repository: GitHubRepository { recommendation.repository }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(repository.fullName)
                            .font(.title.bold())
                            .foregroundStyle(.white)
                            .fixedSize(horizontal: false, vertical: true)

                        Text(repository.description ?? "No description provided.")
                            .font(.body)
                            .foregroundStyle(.white.opacity(0.68))
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    HStack(spacing: 10) {
                        metric("Stars", value: repository.stargazersCount.formatted(), image: "star.fill")
                        metric("Forks", value: repository.forksCount.formatted(), image: "tuningfork")
                        metric("Issues", value: (repository.openIssuesCount ?? 0).formatted(), image: "smallcircle.filled.circle")
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Why this repo?")
                            .font(.headline)
                            .foregroundStyle(.white)

                        Text(recommendation.explanation)
                            .foregroundStyle(.white.opacity(0.72))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(16)
                    .background(Color.gitElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                    if !repository.topics.isEmpty {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 8)], alignment: .leading, spacing: 8) {
                            ForEach(repository.topics, id: \.self) { topic in
                                Text(topic)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.white.opacity(0.78))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 8)
                                    .background(Color.white.opacity(0.07))
                                    .clipShape(Capsule())
                            }
                        }
                    }

                    Button(action: openAction) {
                        Label("Open on GitHub", systemImage: "arrow.up.right")
                            .font(.headline.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(Color.gitAccent)
                            .foregroundStyle(Color.gitBackground)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .padding(20)
            }
            .background(Color.gitBackground.ignoresSafeArea())
            .navigationTitle("Repository")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func metric(_ title: String, value: String, image: String) -> some View {
        VStack(spacing: 7) {
            Image(systemName: image)
                .foregroundStyle(Color.gitAccent)
            Text(value)
                .font(.headline.bold())
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(title)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.55))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color.gitElevated)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}
