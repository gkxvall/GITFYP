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

    let preferences: UserPreferences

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

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await reload(force: true) }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .foregroundStyle(.white)
                }
            }
            .toolbarBackground(Color.gitBackground.opacity(0.9), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .task {
            await reload(force: false)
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
                ForEach(viewModel.recommendations) { recommendation in
                    RepoCardView(
                        recommendation: recommendation,
                        onSave: { viewModel.saveCurrent(context: modelContext) },
                        onSkip: {
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                                viewModel.skipCurrent(context: modelContext)
                                selectedID = viewModel.currentRecommendation?.id
                            }
                        },
                        onOpen: {
                            viewModel.openedCurrent(context: modelContext)
                            openURL(recommendation.repository.htmlURL)
                        },
                        onMoreLikeThis: { viewModel.moreLikeCurrent(context: modelContext) },
                        onNotInterested: {
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                                viewModel.notInterestedCurrent(context: modelContext)
                                selectedID = viewModel.currentRecommendation?.id
                            }
                        },
                        onDetails: { detailRepository = recommendation }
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
        ))
        .modelContainer(SampleData.previewContainer)
    }
}
