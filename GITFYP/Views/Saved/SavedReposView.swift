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

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.repositories.isEmpty {
                    EmptyStateView(
                        systemImage: "bookmark",
                        title: "No saved repositories yet",
                        message: "Save projects from the feed and they will stay here after restart."
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.repositories) { repository in
                                SavedRepoRowView(
                                    repository: repository,
                                    openAction: {
                                        openURL(repository.htmlURL)
                                    },
                                    removeAction: {
                                        withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                                            viewModel.remove(repository, context: modelContext)
                                        }
                                    }
                                )
                            }
                        }
                        .padding(16)
                    }
                    .scrollIndicators(.hidden)
                }
            }
            .background(Color.gitBackground.ignoresSafeArea())
            .navigationTitle("Saved")
            .toolbarBackground(Color.gitBackground.opacity(0.9), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .onAppear {
            viewModel.load(context: modelContext)
        }
    }
}

struct SavedReposView_Previews: PreviewProvider {
    static var previews: some View {
        SavedReposView()
            .modelContainer(SampleData.previewContainer)
    }
}
