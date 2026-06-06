//
//  FeedView.swift
//  GITFYP
//

import SwiftData
import SwiftUI

struct FeedView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.openURL) private var openURL
    @StateObject private var viewModel = FeedViewModel()
    @State private var selectedID: Int?
    @State private var detailRepository: RecommendedRepository?
    @AppStorage("repoSwipeActionCount") private var repoSwipeActionCount = 0

    let preferences: UserPreferences
    let refreshSignal: FeedRefreshSignal

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                ZStack {
                    Color.gitBackground.ignoresSafeArea()

                    switch viewModel.state {
                    case .idle, .loading:
                        LoadingView()
                    case .loaded:
                        feed(in: proxy)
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
                            fallbackBanner(message)
                            Spacer()
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 10)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("GITFYP")
                            .font(.headline.bold())
                            .foregroundStyle(.white)

                        Text("GitHub For You")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.55))
                    }
                }

            }
            .toolbarBackground(Color.gitBackground.opacity(0.9), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .task {
            await reload(force: false)
        }
        .onChange(of: refreshSignal.value) { _, _ in
            Task { await reload(force: true) }
        }
        .sheet(item: $detailRepository) { recommendation in
            RepoDetailView(recommendation: recommendation) {
                viewModel.openedCurrent(context: modelContext)
                openURL(recommendation.repository.htmlURL)
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .onChange(of: selectedID) { _, newValue in
            guard let newValue,
                  let index = viewModel.recommendations.firstIndex(where: { $0.id == newValue }) else {
                return
            }
            viewModel.currentIndex = index
            viewModel.markViewed(viewModel.currentRecommendation, context: modelContext)
        }
    }

    private func feed(in proxy: GeometryProxy) -> some View {
        ScrollView(.vertical) {
            LazyVStack(spacing: 0) {
                ForEach(Array(viewModel.recommendations.enumerated()), id: \.element.id) { index, recommendation in
                    RepoCardView(
                        recommendation: recommendation,
                        showSwipeHint: repoSwipeActionCount < 3 && index < 3,
                        onSwipeSave: {
                            repoSwipeActionCount += 1
                            viewModel.save(recommendation, context: modelContext)
                        },
                        onSwipeMore: {
                            repoSwipeActionCount += 1
                            viewModel.moreLike(recommendation, context: modelContext)
                            detailRepository = recommendation
                        },
                        onOpen: {
                            viewModel.openedCurrent(context: modelContext)
                            openURL(recommendation.repository.htmlURL)
                        }
                    )
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .id(recommendation.id)
                }
            }
            .scrollTargetLayout()
        }
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: $selectedID)
        .refreshable {
            guard viewModel.currentIndex == 0 else { return }
            await reload(force: true)
        }
        .onAppear {
            selectedID = viewModel.recommendations.first?.id
            viewModel.markViewed(viewModel.currentRecommendation, context: modelContext)
        }
    }

    private func fallbackBanner(_ message: String) -> some View {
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
        selectedID = viewModel.recommendations.first?.id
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
