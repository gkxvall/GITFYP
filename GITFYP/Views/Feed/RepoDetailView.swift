//
//  RepoDetailView.swift
//  GITFYP
//

import SwiftUI

struct RepoDetailView: View {
    @StateObject private var viewModel: RepoDetailViewModel
    @State private var isSaved: Bool
    let saveAction: () -> Void
    let openAction: () -> Void

    private var repository: GitHubRepository { viewModel.repository }

    init(
        recommendation: RecommendedRepository,
        isSaved: Bool,
        saveAction: @escaping () -> Void,
        openAction: @escaping () -> Void
    ) {
        _viewModel = StateObject(wrappedValue: RepoDetailViewModel(recommendation: recommendation))
        _isSaved = State(initialValue: isSaved)
        self.saveAction = saveAction
        self.openAction = openAction
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                stats
                metadataSection
                topics
                reason
                actionButtons
                readmeSection
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
        .background(Color.gitBackground.ignoresSafeArea())
        .navigationTitle(repository.name)
        .navigationBarTitleDisplayMode(.inline)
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
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                metric("Stars", value: DateFormatterHelper.compactNumber(repository.stargazersCount), image: "star")
                metric("Forks", value: DateFormatterHelper.compactNumber(repository.forksCount), image: "tuningfork")
                metric("Issues", value: DateFormatterHelper.compactNumber(repository.openIssuesCount ?? 0), image: "smallcircle.filled.circle")
                if let watchersCount = repository.watchersCount {
                    metric("Watchers", value: DateFormatterHelper.compactNumber(watchersCount), image: "eye")
                }
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 112), spacing: 10)], spacing: 10) {
                metric("Stars", value: DateFormatterHelper.compactNumber(repository.stargazersCount), image: "star")
                metric("Forks", value: DateFormatterHelper.compactNumber(repository.forksCount), image: "tuningfork")
                metric("Issues", value: DateFormatterHelper.compactNumber(repository.openIssuesCount ?? 0), image: "smallcircle.filled.circle")
                if let watchersCount = repository.watchersCount {
                    metric("Watchers", value: DateFormatterHelper.compactNumber(watchersCount), image: "eye")
                }
            }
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

    private var metadataSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            metadataRow {
                languageItem
                if let license = repository.displayLicense {
                    metadataItem("doc.text", license)
                }
            }

            metadataRow {
                Text("Updated \(repository.displayUpdatedAt)")
                if let created = repository.displayCreatedAt {
                    Text("Created \(created)")
                }
            }

            if let branch = repository.defaultBranch {
                metadataRow {
                    metadataItem("arrow.branch", branch)
                }
            }
        }
        .font(.caption.weight(.medium))
        .foregroundStyle(Color.gitMutedText)
        .padding(12)
        .background(Color.gitSurface)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.gitBorder, lineWidth: 1)
        }
    }

    @ViewBuilder
    private func metadataRow<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 14, content: content)
            VStack(alignment: .leading, spacing: 8, content: content)
        }
    }

    private var languageItem: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(Color.gitSuccess)
                .frame(width: 9, height: 9)
            Text(repository.primaryLanguage)
        }
    }

    private func metadataItem(_ systemImage: String, _ text: String) -> some View {
        Label(text, systemImage: systemImage)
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
        VStack(alignment: .leading, spacing: 10) {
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

            readmeContent
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.top, 4)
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
                Text(error.localizedCaseInsensitiveContains("does not have") ? "No README found." : "README unavailable")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                Text(error)
                    .font(.caption)
                    .foregroundStyle(Color.gitMutedText)
                    .fixedSize(horizontal: false, vertical: true)

                Button {
                    Task { await viewModel.retryReadme() }
                } label: {
                    Label("Retry", systemImage: "arrow.clockwise")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(Color.gitElevated)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .stroke(Color.gitBorder, lineWidth: 1)
                        }
                }
                .buttonStyle(.plain)
            }
        } else if viewModel.readmeText.isEmpty {
            Text("No README content available.")
                .font(.subheadline)
                .foregroundStyle(Color.gitMutedText)
        } else {
            GitHubMarkdownView(
                html: viewModel.readmeHTML.isEmpty
                    ? ReadmeRenderer.fallbackHTMLDocument(markdown: viewModel.readmeText, repository: repository)
                    : viewModel.readmeHTML,
                repository: repository
            )
        }
    }

    private var actionButtons: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                saveButton
                openButton
            }

            VStack(spacing: 10) {
                saveButton
                openButton
            }
        }
    }

    private var saveButton: some View {
        Button {
            saveAction()
            isSaved.toggle()
        } label: {
            Label(isSaved ? "Saved" : "Save", systemImage: isSaved ? "bookmark.fill" : "bookmark")
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.gitSurface)
                .foregroundStyle(isSaved ? Color.gitSuccess : .white)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(isSaved ? Color.gitSuccess.opacity(0.55) : Color.gitBorder, lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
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
