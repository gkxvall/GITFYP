//
//  RepoDetailView.swift
//  GITFYP
//

import SwiftUI

struct RepoDetailView: View {
    @StateObject private var viewModel: RepoDetailViewModel
    let openAction: () -> Void

    private var repository: GitHubRepository { viewModel.repository }

    init(recommendation: RecommendedRepository, openAction: @escaping () -> Void) {
        _viewModel = StateObject(wrappedValue: RepoDetailViewModel(recommendation: recommendation))
        self.openAction = openAction
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    stats
                    topics
                    reason
                    readmeSection
                    openButton
                }
                .padding(16)
            }
            .background(Color.gitBackground.ignoresSafeArea())
            .navigationTitle("Repository")
            .navigationBarTitleDisplayMode(.inline)
        }
        .task {
            await viewModel.loadReadme()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 10) {
                ownerAvatar

                VStack(alignment: .leading, spacing: 3) {
                    Text(repository.ownerName)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(Color.gitMutedText)

                    Text(repository.fullName)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(Color.gitAccent)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Text(repository.description ?? "No description provided.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.76))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .background(Color.gitSurface)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.gitBorder, lineWidth: 1)
        }
    }

    private var ownerAvatar: some View {
        Group {
            if let avatarURL = repository.owner.avatarURL {
                AsyncImage(url: avatarURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    default:
                        avatarFallback
                    }
                }
            } else {
                avatarFallback
            }
        }
        .frame(width: 38, height: 38)
        .clipShape(Circle())
        .overlay {
            Circle().stroke(Color.gitBorder, lineWidth: 1)
        }
    }

    private var avatarFallback: some View {
        Text(String(repository.ownerName.prefix(1)).uppercased())
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .frame(width: 38, height: 38)
            .background(Color.gitElevated)
    }

    private var stats: some View {
        HStack(spacing: 10) {
            metric("Stars", value: repository.stargazersCount.formatted(), image: "star")
            metric("Forks", value: repository.forksCount.formatted(), image: "tuningfork")
            metric("Issues", value: (repository.openIssuesCount ?? 0).formatted(), image: "smallcircle.filled.circle")
        }
    }

    private func metric(_ title: String, value: String, image: String) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Label(value, systemImage: image)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Text(title)
                .font(.caption)
                .foregroundStyle(Color.gitMutedText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.gitSurface)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.gitBorder, lineWidth: 1)
        }
    }

    @ViewBuilder
    private var topics: some View {
        if !repository.topics.isEmpty {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: 8)], alignment: .leading, spacing: 8) {
                ForEach(repository.topics, id: \.self) { topic in
                    Text(topic)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(Color.gitAccent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.gitAccent.opacity(0.13))
                        .clipShape(Capsule())
                }
            }
        }
    }

    private var reason: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Recommendation")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.gitMutedText)

            Text(viewModel.recommendation.explanation)
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.76))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .background(Color.gitSurface)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.gitBorder, lineWidth: 1)
        }
    }

    private var readmeSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Label("README.md", systemImage: "book.closed")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)

                Spacer()

                if viewModel.isLoadingReadme {
                    ProgressView()
                        .scaleEffect(0.8)
                        .tint(Color.gitMutedText)
                }
            }
            .padding(12)
            .background(Color.gitElevated)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Color.gitBorder)
                    .frame(height: 1)
            }

            readmeContent
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.gitSurface)
        }
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.gitBorder, lineWidth: 1)
        }
    }

    @ViewBuilder
    private var readmeContent: some View {
        if viewModel.isLoadingReadme {
            VStack(alignment: .leading, spacing: 10) {
                Text("Loading README")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                Text("Fetching the repository README from GitHub.")
                    .font(.caption)
                    .foregroundStyle(Color.gitMutedText)
            }
        } else if let error = viewModel.readmeError {
            VStack(alignment: .leading, spacing: 10) {
                Text("README unavailable")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                Text(error)
                    .font(.caption)
                    .foregroundStyle(Color.gitMutedText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } else if viewModel.readmeText.isEmpty {
            Text("No README content available.")
                .font(.subheadline)
                .foregroundStyle(Color.gitMutedText)
        } else {
            GitHubMarkdownView(markdown: viewModel.readmeText)
        }
    }

    private var openButton: some View {
        Button(action: openAction) {
            Label("Open on GitHub", systemImage: "arrow.up.right")
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.gitAccent)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
