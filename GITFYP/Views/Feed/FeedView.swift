//
//  FeedView.swift
//  GITFYP
//

import SwiftData
import SwiftUI

struct FeedView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.openURL) private var openURL
    @Query private var savedRepositories: [SavedRepository]
    @StateObject private var viewModel = FeedViewModel()
    @State private var detailRepository: RecommendedRepository?
    @State private var commentRepository: GitHubRepository?
    @State private var sharePayload: SharePayload?
    @State private var isFeedIconHidden = false

    let preferences: UserPreferences
    let refreshSignal: FeedRefreshSignal

    var body: some View {
        NavigationStack {
            ZStack {
                Color.gitBackground.ignoresSafeArea()

                switch viewModel.state {
                case .idle, .loading:
                    LoadingView()
                case .loaded:
                    timeline
                case .empty:
                    EmptyStateView(
                        systemImage: "sparkle.magnifyingglass",
                        title: "Your feed needs a refill",
                        message: "You have cleared the current batch. Pull in fresh GitHub repositories.",
                        buttonTitle: "Refresh Feed"
                    ) {
                        Task { await reload(force: true) }
                    }
                case .error(let message):
                    ErrorStateView(title: "Could not load GitHub", message: message) {
                        Task { await reload(force: true) }
                    }
                }

                if let message = viewModel.fallbackMessage, viewModel.state == .loaded {
                    VStack {
                        topBanner(message)
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                }

                if viewModel.isRefreshing {
                    VStack {
                        topRefreshIndicator
                        Spacer()
                    }
                    .padding(.top, 10)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    toolbarIconButton(systemImage: "line.3.horizontal.decrease", accessibilityLabel: "Filter")
                }

                ToolbarItem(placement: .principal) {
                    feedNavigationIcon
                }

                ToolbarItem(placement: .topBarTrailing) {
                    toolbarIconButton(systemImage: "magnifyingglass", accessibilityLabel: "Search")
                }
            }
            .toolbarBackground(Color.gitBackground.opacity(0.9), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .navigationDestination(item: $detailRepository) { recommendation in
                RepoDetailView(
                    recommendation: recommendation,
                    isSaved: isSaved(recommendation.repository),
                    saveAction: {
                        viewModel.toggleSaved(recommendation, context: modelContext)
                    },
                    openAction: {
                        viewModel.opened(recommendation, context: modelContext)
                        openURL(recommendation.repository.htmlURL)
                    }
                )
            }
        }
        .task {
            await reload(force: false)
        }
        .onChange(of: refreshSignal.value) { _, _ in
            Task { await reload(force: true) }
        }
        .sheet(item: $commentRepository) { repository in
            CommentSheetView(repository: repository)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $sharePayload) { payload in
            ShareSheet(items: payload.items)
        }
    }

    private var feedNavigationIcon: some View {
        Image("icon")
            .renderingMode(.original)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: 28, height: 28)
            .opacity(isFeedIconHidden ? 0 : 1)
            .scaleEffect(isFeedIconHidden ? 0.86 : 1)
            .animation(.easeOut(duration: 0.18), value: isFeedIconHidden)
            .accessibilityLabel("GITFYP")
    }

    private func toolbarIconButton(systemImage: String, accessibilityLabel: String) -> some View {
        Button {
        } label: {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(Color.gitMutedText)
                .frame(width: 30, height: 30)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }

    private var timeline: some View {
        ScrollView(.vertical) {
            LazyVStack(spacing: 0) {
                GeometryReader { proxy in
                    Color.clear
                        .preference(
                            key: FeedScrollOffsetPreferenceKey.self,
                            value: proxy.frame(in: .named("feedScroll")).minY
                        )
                }
                .frame(height: 0)

                ForEach(viewModel.recommendations, id: \.id) { recommendation in
                    RepoCardView(
                        recommendation: recommendation,
                        isSaved: isSaved(recommendation.repository),
                        readmeImageURL: viewModel.readmeImageURLs[recommendation.repository.id],
                        onSave: {
                            viewModel.toggleSaved(recommendation, context: modelContext)
                        },
                        onComment: {
                            commentRepository = recommendation.repository
                        },
                        onOpen: {
                            viewModel.opened(recommendation, context: modelContext)
                            openURL(recommendation.repository.htmlURL)
                        },
                        onShare: {
                            sharePayload = SharePayload(items: shareItems(for: recommendation.repository))
                        },
                        onMore: {
                            viewModel.moreLike(recommendation, context: modelContext)
                            detailRepository = recommendation
                        }
                    )
                    .onAppear {
                        viewModel.markViewed(recommendation, context: modelContext)
                    }
                    .task(id: recommendation.id) {
                        await viewModel.loadReadmeImage(for: recommendation)
                    }

                    Divider()
                        .overlay(Color.gitBorder)
                }
            }
            .padding(.bottom, 24)
        }
        .coordinateSpace(name: "feedScroll")
        .scrollIndicators(.hidden)
        .onPreferenceChange(FeedScrollOffsetPreferenceKey.self) { offset in
            isFeedIconHidden = offset < -18
        }
        .refreshable {
            await reload(force: true)
        }
    }

    private var topRefreshIndicator: some View {
        ProgressView()
            .tint(Color.gitAccent)
            .padding(9)
            .background(Color.gitSurface)
            .clipShape(Circle())
            .overlay {
                Circle().stroke(Color.gitBorder, lineWidth: 1)
            }
    }

    private func topBanner(_ message: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "wifi.slash")
                .foregroundStyle(Color.gitWarning)

            Text(message)
                .font(.caption.weight(.semibold))
                .lineLimit(2)
                .foregroundStyle(.white.opacity(0.82))

            Spacer()
        }
        .padding(12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private func reload(force: Bool) async {
        await viewModel.load(preferences: preferences, context: modelContext, forceRefresh: force)
    }

    private func shareItems(for repository: GitHubRepository) -> [Any] {
        var text = repository.fullName
        if let description = repository.description, !description.isEmpty {
            text += "\n\(description)"
        }
        return [text, repository.htmlURL]
    }

    private func isSaved(_ repository: GitHubRepository) -> Bool {
        savedRepositories.contains { $0.repositoryID == repository.id }
    }
}

private struct FeedScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct FeedView_Previews: PreviewProvider {
    static var previews: some View {
        FeedView(preferences: UserPreferences(
            selectedLanguages: ["Swift"],
            selectedInterests: ["iOS"],
            skillLevel: .intermediate,
            goal: .projectIdeas,
            onboardingCompleted: true
        ), refreshSignal: FeedRefreshSignal())
        .modelContainer(SampleData.previewContainer)
    }
}
