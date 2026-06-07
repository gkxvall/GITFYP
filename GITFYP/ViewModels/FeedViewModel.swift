//
//  FeedViewModel.swift
//  GITFYP
//

import Foundation
import Combine
import SwiftData

enum FeedState: Equatable {
    case idle
    case loading
    case loaded
    case empty
    case error(String)
}

@MainActor
final class FeedViewModel: ObservableObject {
    @Published private(set) var recommendations: [RecommendedRepository] = []
    @Published private(set) var readmeImageURLs: [Int: URL] = [:]
    @Published var state: FeedState = .idle
    @Published var fallbackMessage: String?
    @Published private(set) var isRefreshing = false

    private let apiService: GitHubAPIService
    private let recommendationService: RecommendationService
    private var loadingReadmeImageIDs = Set<Int>()
    private var completedReadmeImageIDs = Set<Int>()

    init(
        apiService: GitHubAPIService? = nil,
        recommendationService: RecommendationService? = nil
    ) {
        self.apiService = apiService ?? GitHubAPIService()
        self.recommendationService = recommendationService ?? RecommendationService()
    }

    func load(preferences: UserPreferences, context: ModelContext, forceRefresh: Bool = false) async {
        guard forceRefresh || recommendations.isEmpty else { return }

        let shouldKeepCurrentFeed = forceRefresh && !recommendations.isEmpty
        if shouldKeepCurrentFeed {
            isRefreshing = true
        } else {
            state = .loading
        }
        fallbackMessage = nil

        let interactions = PersistenceService.fetchInteractions(in: context)

        do {
            let repositories = try await apiService.fetchRepositories(for: preferences)
            apply(repositories, preferences: preferences, interactions: interactions)
        } catch {
            fallbackMessage = error.localizedDescription
            if !shouldKeepCurrentFeed {
                apply(SampleData.repositories, preferences: preferences, interactions: interactions)
            }
        }

        isRefreshing = false
    }

    func markViewed(_ recommendation: RecommendedRepository?, context: ModelContext) {
        guard let recommendation else { return }
        PersistenceService.addInteraction(.viewed, repository: recommendation.repository, in: context)
    }

    func save(_ recommendation: RecommendedRepository, context: ModelContext) {
        PersistenceService.save(recommendation.repository, in: context)
    }

    func toggleSaved(_ recommendation: RecommendedRepository, context: ModelContext) {
        _ = PersistenceService.toggleSaved(recommendation.repository, in: context)
    }

    func opened(_ recommendation: RecommendedRepository, context: ModelContext) {
        PersistenceService.addInteraction(.opened, repository: recommendation.repository, in: context)
    }

    func moreLike(_ recommendation: RecommendedRepository, context: ModelContext) {
        PersistenceService.addInteraction(.moreLikeThis, repository: recommendation.repository, in: context)
    }

    func refresh(preferences: UserPreferences, context: ModelContext) async {
        await load(preferences: preferences, context: context, forceRefresh: true)
    }

    func loadReadmeImage(for recommendation: RecommendedRepository) async {
        let repository = recommendation.repository
        guard !loadingReadmeImageIDs.contains(repository.id),
              !completedReadmeImageIDs.contains(repository.id) else {
            return
        }

        loadingReadmeImageIDs.insert(repository.id)
        defer {
            loadingReadmeImageIDs.remove(repository.id)
            completedReadmeImageIDs.insert(repository.id)
        }

        do {
            let markdown = try await apiService.fetchReadme(for: repository)
            if let imageURL = ReadmeRenderer.firstDisplayImageURL(
                in: markdown,
                repository: repository
            ) {
                readmeImageURLs[repository.id] = imageURL
            }
        } catch {
            return
        }
    }

    private func apply(
        _ repositories: [GitHubRepository],
        preferences: UserPreferences,
        interactions: [RepoInteraction]
    ) {
        recommendations = recommendationService.rank(
            repositories: repositories,
            preferences: preferences,
            interactions: interactions
        )
        state = recommendations.isEmpty ? .empty : .loaded
    }
}
