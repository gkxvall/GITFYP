//
//  SavedReposView.swift
//  GITFYP
//

import SwiftData
import SwiftUI

struct SavedReposView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.openURL) private var openURL
    @StateObject private var viewModel = SavedReposViewModel()
    @State private var detailRepository: RecommendedRepository?
    @State private var commentRepository: GitHubRepository?
    @State private var sharePayload: SharePayload?

    var body: some View {
        NavigationStack {
            ZStack {
                Color.gitBackground.ignoresSafeArea()

                if viewModel.repositories.isEmpty {
                    EmptyStateView(
                        systemImage: "bookmark",
                        title: "No saved repositories yet",
                        message: "Save projects from the feed and they will stay here after restart."
                    )
                } else {
                    savedTimeline
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    toolbarIconButton(systemImage: "line.3.horizontal.decrease", accessibilityLabel: "Filter")
                }

                ToolbarItem(placement: .principal) {
                    Text("Saved")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.white)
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
                    isSaved: true,
                    saveAction: {
                        viewModel.remove(recommendation.repository, context: modelContext)
                    },
                    openAction: {
                        openURL(recommendation.repository.htmlURL)
                    }
                )
            }
        }
        .onAppear {
            viewModel.load(context: modelContext)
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

    private var savedTimeline: some View {
        ScrollView(.vertical) {
            LazyVStack(spacing: 0) {
                ForEach(viewModel.repositories) { savedRepository in
                    let repository = savedRepository.asRepository
                    let recommendation = recommendation(for: repository)

                    RepoCardView(
                        recommendation: recommendation,
                        isSaved: true,
                        readmeImageURL: nil,
                        onSave: {
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                                viewModel.remove(repository, context: modelContext)
                            }
                        },
                        onComment: {
                            commentRepository = repository
                        },
                        onOpen: {
                            openURL(repository.htmlURL)
                        },
                        onShare: {
                            sharePayload = SharePayload(items: shareItems(for: repository))
                        },
                        onMore: {
                            detailRepository = recommendation
                        }
                    )

                    Divider()
                        .overlay(Color.gitBorder)
                }
            }
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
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

    private func recommendation(for repository: GitHubRepository) -> RecommendedRepository {
        RecommendedRepository(
            repository: repository,
            score: 0,
            explanation: "Saved to your GitHub For You Page."
        )
    }

    private func shareItems(for repository: GitHubRepository) -> [Any] {
        var text = repository.fullName
        if let description = repository.description, !description.isEmpty {
            text += "\n\(description)"
        }
        return [text, repository.htmlURL]
    }

}

struct SavedReposView_Previews: PreviewProvider {
    static var previews: some View {
        SavedReposView()
            .modelContainer(SampleData.previewContainer)
    }
}
