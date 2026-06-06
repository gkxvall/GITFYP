//
//  RepoCardView.swift
//  GITFYP
//

import SwiftUI
import UIKit

struct RepoCardView: View {
    let recommendation: RecommendedRepository
    let showSwipeHint: Bool
    let onSwipeSave: () -> Void
    let onSwipeMore: () -> Void
    let onOpen: () -> Void

    @State private var dragOffset: CGFloat = 0
    @State private var savedConfirmationVisible = false

    private let actionThreshold: CGFloat = 92
    private var repository: GitHubRepository { recommendation.repository }

    var body: some View {
        ZStack {
            Color.gitBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer(minLength: 18)

                ZStack {
                    SwipeActionBackgroundView(offset: dragOffset)

                    card
                        .offset(x: dragOffset)
                        .simultaneousGesture(horizontalSwipeGesture)
                }
                .padding(.horizontal, 14)

                if showSwipeHint {
                    Text("Swipe left to save • Swipe right for README")
                        .font(.caption)
                        .foregroundStyle(Color.gitMutedText)
                        .padding(.top, 12)
                        .transition(.opacity)
                }

                Spacer(minLength: 18)
            }

            if savedConfirmationVisible {
                savedConfirmation
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .frame(maxHeight: .infinity, alignment: .top)
                    .padding(.top, 18)
            }
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 16) {
            repoImage
            header
            description
            metadata
            topics
            reason
        }
        .padding(16)
        .background(Color.gitSurface)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.gitBorder, lineWidth: 1)
        }
    }

    @ViewBuilder
    private var repoImage: some View {
        if let url = repository.openGraphImageURL {
            AsyncImage(url: url) { phase in
                if case .success(let image) = phase {
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 150)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(Color.gitBorder, lineWidth: 1)
                        }
                        .clipped()
                }
            }
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            ownerAvatar

            VStack(alignment: .leading, spacing: 5) {
                Text(repository.ownerName)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color.gitMutedText)

                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text(repository.ownerName)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.gitAccent)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)

                    Text("/")
                        .font(.headline)
                        .foregroundStyle(Color.gitMutedText)

                    Text(repository.repoName)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.gitAccent)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                .accessibilityLabel(repository.fullName)
            }

            Spacer(minLength: 8)

            Button(action: onOpen) {
                Image(systemName: "arrow.up.right")
                    .font(.subheadline.weight(.semibold))
                    .frame(width: 32, height: 32)
                    .foregroundStyle(Color.gitMutedText)
                    .background(Color.gitElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .stroke(Color.gitBorder, lineWidth: 1)
                    }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Open on GitHub")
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
            .frame(width: 36, height: 36)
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
            .frame(width: 36, height: 36)
            .background(Color.gitElevated)
            .clipShape(Circle())
            .overlay {
                Circle().stroke(Color.gitBorder, lineWidth: 1)
            }
    }

    private var description: some View {
        Text(repository.description ?? "No description provided.")
            .font(.subheadline)
            .lineSpacing(3)
            .foregroundStyle(.white.opacity(0.78))
            .fixedSize(horizontal: false, vertical: true)
    }

    private var metadata: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 14) {
                metadataItems
            }

            VStack(alignment: .leading, spacing: 8) {
                metadataItems
            }
        }
        .font(.caption.weight(.medium))
        .foregroundStyle(Color.gitMutedText)
    }

    @ViewBuilder
    private var metadataItems: some View {
        if repository.language != nil {
            HStack(spacing: 6) {
                Circle()
                    .fill(Color.gitSuccess)
                    .frame(width: 9, height: 9)
                Text(repository.primaryLanguage)
            }
        }

        Label(repository.stargazersCount.formatted(), systemImage: "star")
        Label(repository.forksCount.formatted(), systemImage: "tuningfork")
        Label((repository.openIssuesCount ?? 0).formatted(), systemImage: "smallcircle.filled.circle")
        Text("Updated \(repository.displayUpdatedAt)")
    }

    @ViewBuilder
    private var topics: some View {
        if !repository.topics.isEmpty {
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(repository.topics.prefix(8), id: \.self) { topic in
                        Text(topic)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(Color.gitAccent)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.gitAccent.opacity(0.13))
                            .clipShape(Capsule())
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
    }

    private var reason: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("Why this repo")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.gitMutedText)

            Text(recommendation.explanation)
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.74))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .background(Color.gitElevated.opacity(0.7))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.gitBorder, lineWidth: 1)
        }
    }

    private var savedConfirmation: some View {
        Label("Saved", systemImage: "bookmark.fill")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color.gitSuccess)
            .clipShape(Capsule())
    }

    private var horizontalSwipeGesture: some Gesture {
        DragGesture(minimumDistance: 18)
            .onChanged { value in
                let horizontal = abs(value.translation.width)
                let vertical = abs(value.translation.height)

                guard horizontal > vertical * 1.35 else {
                    dragOffset = 0
                    return
                }

                dragOffset = max(min(value.translation.width, 132), -132)
            }
            .onEnded { value in
                let horizontal = abs(value.translation.width)
                let vertical = abs(value.translation.height)
                let finalOffset = value.translation.width

                guard horizontal > vertical * 1.35 else {
                    resetDrag()
                    return
                }

                if finalOffset <= -actionThreshold {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    onSwipeSave()
                    showSavedConfirmation()
                } else if finalOffset >= actionThreshold {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    onSwipeMore()
                }

                resetDrag()
            }
    }

    private func resetDrag() {
        withAnimation(.spring(response: 0.24, dampingFraction: 0.86)) {
            dragOffset = 0
        }
    }

    private func showSavedConfirmation() {
        withAnimation(.easeOut(duration: 0.18)) {
            savedConfirmationVisible = true
        }

        Task {
            try? await Task.sleep(for: .seconds(1.1))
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
            showSwipeHint: true,
            onSwipeSave: {},
            onSwipeMore: {},
            onOpen: {}
        )
    }
}
