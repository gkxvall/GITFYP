//
//  RepoCardView.swift
//  GITFYP
//

import SwiftUI
import UIKit

struct RepoCardView: View {
    let recommendation: RecommendedRepository
    let isSaved: Bool
    let readmeImageURL: URL?
    let onSave: () -> Void
    let onComment: () -> Void
    let onOpen: () -> Void
    let onShare: () -> Void
    let onMore: () -> Void

    @State private var savedConfirmationVisible = false
    @State private var savedConfirmationText = "Saved"
    @State private var savedConfirmationImage = "bookmark.fill"
    @State private var isDescriptionExpanded = false
    @State private var isRecommendationVisible = false

    private var repository: GitHubRepository { recommendation.repository }
    private var visibleTopics: ArraySlice<String> { repository.topics.prefix(3) }
    private var hiddenTopicCount: Int { max(repository.topics.count - visibleTopics.count, 0) }
    private var compactUpdatedAt: String {
        repository.displayUpdatedAt
            .replacingOccurrences(of: "Updated ", with: "")
            .replacingOccurrences(of: " ago", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
    private var shouldShowDescriptionMore: Bool {
        guard let description = repository.description else { return false }
        return description.count > 150
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ownerAvatar

            VStack(alignment: .leading, spacing: 9) {
                VStack(alignment: .leading, spacing: 9) {
                    postHeader
                    title
                    description
                    readmeImage
                    topics
                    statsRow
                    recommendationLine
                }
                .contentShape(Rectangle())
                .onTapGesture(perform: onMore)

                RepoActionButtonsView(
                    isSaved: isSaved,
                    onSave: saveTapped,
                    onComment: onComment,
                    onOpen: onOpen,
                    onShare: onShare,
                    onRecommendationInfo: toggleRecommendation
                )
                .padding(.top, 2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.gitBackground)
        .overlay(alignment: .top) {
            if savedConfirmationVisible {
                savedConfirmation
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .padding(.top, 8)
            }
        }
    }

    private var postHeader: some View {
        HStack(alignment: .center, spacing: 8) {
            Text(repository.ownerName)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.82)

            Spacer(minLength: 8)

            HStack(spacing: 6) {
                metadataBadge(systemImage: "clock", text: compactUpdatedAt)
                licenseBadge
            }
        }
    }

    private var title: some View {
        Text(repository.repoName)
            .font(.headline.weight(.semibold))
            .foregroundStyle(Color.gitAccent)
            .lineLimit(2)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var description: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(repository.description ?? "No description provided.")
                .font(.subheadline)
                .lineSpacing(2)
                .foregroundStyle(.white.opacity(0.82))
                .lineLimit(isDescriptionExpanded ? nil : 3)
                .fixedSize(horizontal: false, vertical: true)

            if shouldShowDescriptionMore {
                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        isDescriptionExpanded.toggle()
                    }
                } label: {
                    Text(isDescriptionExpanded ? "Show less" : "More")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.gitMutedText)
                }
                .buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder
    private var readmeImage: some View {
        if let readmeImageURL {
            AsyncImage(url: readmeImageURL) { phase in
                if case .success(let image) = phase {
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                        .frame(height: 118)
                        .background(Color.gitSurface)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(Color.gitBorder, lineWidth: 1)
                        }
                        .clipped()
                }
            }
            .padding(.top, 2)
        }
    }

    @ViewBuilder
    private var topics: some View {
        if !repository.topics.isEmpty {
            HStack(spacing: 5) {
                ForEach(visibleTopics, id: \.self) { topic in
                    Text(topic)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(Color.gitAccent)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .padding(.horizontal, 8)
                        .frame(maxWidth: 92)
                        .frame(height: 28)
                        .background(Color.gitAccent.opacity(0.12))
                        .clipShape(Capsule())
                }

                if hiddenTopicCount > 0 {
                    Text("+\(hiddenTopicCount)")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(Color.gitMutedText)
                        .lineLimit(1)
                        .padding(.horizontal, 8)
                        .frame(minWidth: 38)
                        .frame(height: 28)
                        .background(Color.gitSurface)
                        .clipShape(Capsule())
                        .overlay {
                            Capsule().stroke(Color.gitBorder, lineWidth: 1)
                        }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 2)
        }
    }

    private var statsRow: some View {
        HStack(spacing: 0) {
            languageItem
                .frame(maxWidth: .infinity, alignment: .leading)
            Spacer(minLength: 8)
            statItem("star", DateFormatterHelper.compactNumber(repository.stargazersCount))
                .frame(maxWidth: .infinity, alignment: .center)
            Spacer(minLength: 8)
            statItem("tuningfork", DateFormatterHelper.compactNumber(repository.forksCount))
                .frame(maxWidth: .infinity, alignment: .center)
            Spacer(minLength: 8)
            statItem("smallcircle.filled.circle", DateFormatterHelper.compactNumber(repository.openIssuesCount ?? 0))
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .font(.caption.weight(.medium))
        .foregroundStyle(Color.gitMutedText)
        .lineLimit(1)
        .minimumScaleFactor(0.72)
        .frame(maxWidth: .infinity)
        .padding(.top, 2)
    }

    private var languageItem: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(languageColor)
                .frame(width: 8, height: 8)
            Text(repository.primaryLanguage)
                .lineLimit(1)
        }
    }

    private func statItem(_ systemImage: String, _ text: String) -> some View {
        Label(text, systemImage: systemImage)
            .lineLimit(1)
            .minimumScaleFactor(0.78)
    }

    @ViewBuilder
    private var licenseBadge: some View {
        if let license = repository.displayLicense {
            metadataBadge(systemImage: "doc.text", text: license)
        }
    }

    private func metadataBadge(systemImage: String, text: String) -> some View {
        Label(text, systemImage: systemImage)
            .font(.caption2.weight(.medium))
            .foregroundStyle(Color.gitMutedText)
            .lineLimit(1)
            .padding(.horizontal, 8)
            .frame(height: 24)
            .background(Color.gitSurface)
            .clipShape(Capsule())
            .overlay {
                Capsule().stroke(Color.gitBorder, lineWidth: 1)
            }
            .fixedSize(horizontal: true, vertical: false)
    }

    @ViewBuilder
    private var recommendationLine: some View {
        if isRecommendationVisible {
            Text(recommendation.explanation)
                .font(.caption)
                .lineSpacing(2)
                .foregroundStyle(Color.gitMutedText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(Color.gitSurface)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(Color.gitBorder, lineWidth: 1)
                }
                .padding(.top, 1)
        }
    }

    @ViewBuilder
    private var ownerAvatar: some View {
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
            .frame(width: 42, height: 42)
            .clipShape(Circle())
            .overlay {
                Circle().stroke(Color.gitBorder, lineWidth: 1)
            }
        } else {
            avatarFallback
        }
    }

    private var avatarFallback: some View {
        Text(String(repository.ownerName.prefix(1)).uppercased())
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .frame(width: 42, height: 42)
            .background(Color.gitElevated)
            .clipShape(Circle())
            .overlay {
                Circle().stroke(Color.gitBorder, lineWidth: 1)
            }
    }

    private var languageColor: Color {
        switch repository.primaryLanguage.lowercased() {
        case "swift": .orange
        case "python": .yellow
        case "javascript", "typescript": .yellow
        case "rust": .brown
        case "go": .cyan
        case "kotlin": .purple
        case "java": .red
        default: .gitSuccess
        }
    }

    private var savedConfirmation: some View {
        Label(savedConfirmationText, systemImage: savedConfirmationImage)
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(savedConfirmationText == "Saved" ? Color.gitSuccess : Color.gitSurface)
            .clipShape(Capsule())
            .overlay {
                Capsule().stroke(Color.gitBorder, lineWidth: 1)
            }
    }

    private func saveTapped() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        savedConfirmationText = isSaved ? "Removed" : "Saved"
        savedConfirmationImage = isSaved ? "bookmark.slash" : "bookmark.fill"
        onSave()
        showSavedConfirmation()
    }

    private func toggleRecommendation() {
        withAnimation(.easeInOut(duration: 0.18)) {
            isRecommendationVisible.toggle()
        }
    }

    private func showSavedConfirmation() {
        withAnimation(.easeOut(duration: 0.18)) {
            savedConfirmationVisible = true
        }

        Task {
            try? await Task.sleep(for: .seconds(1.0))
            withAnimation(.easeIn(duration: 0.18)) {
                savedConfirmationVisible = false
            }
        }
    }
}

struct RepoCardView_Previews: PreviewProvider {
    static var previews: some View {
        RepoCardView(
            recommendation: RecommendedRepository(
                repository: SampleData.repositories[0],
                score: 92,
                explanation: "Recommended because it matches Swift, iOS, and your goal to find project ideas."
            ),
            isSaved: false,
            readmeImageURL: nil,
            onSave: {},
            onComment: {},
            onOpen: {},
            onShare: {},
            onMore: {}
        )
        .background(Color.gitBackground)
        .previewLayout(.sizeThatFits)
    }
}
