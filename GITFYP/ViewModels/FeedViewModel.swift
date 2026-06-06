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
    @Published var state: FeedState = .idle
    @Published var currentIndex = 0
    @Published var fallbackMessage: String?

    private let apiService: GitHubAPIService
    private let recommendationService: RecommendationService

    init(
        apiService: GitHubAPIService? = nil,
        recommendationService: RecommendationService? = nil
    ) {
        self.apiService = apiService ?? GitHubAPIService()
        self.recommendationService = recommendationService ?? RecommendationService()
    }

    var currentRecommendation: RecommendedRepository? {
        guard recommendations.indices.contains(currentIndex) else { return nil }
        return recommendations[currentIndex]
    }

    func load(preferences: UserPreferences, context: ModelContext, forceRefresh: Bool = false) async {
        guard forceRefresh || recommendations.isEmpty else { return }
        state = .loading
        fallbackMessage = nil

        let interactions = PersistenceService.fetchInteractions(in: context)

        do {
            let repositories = try await apiService.fetchRepositories(for: preferences)
            apply(repositories, preferences: preferences, interactions: interactions)
        } catch {
            fallbackMessage = error.localizedDescription
            apply(SampleData.repositories, preferences: preferences, interactions: interactions)
        }
    }

    func markViewed(_ recommendation: RecommendedRepository?, context: ModelContext) {
        guard let recommendation else { return }
        PersistenceService.addInteraction(.viewed, repository: recommendation.repository, in: context)
    }

    func saveCurrent(context: ModelContext) {
        guard let repository = currentRecommendation?.repository else { return }
        PersistenceService.save(repository, in: context)
    }

    func save(_ recommendation: RecommendedRepository, context: ModelContext) {
        PersistenceService.save(recommendation.repository, in: context)
    }

    func openedCurrent(context: ModelContext) {
        guard let repository = currentRecommendation?.repository else { return }
        PersistenceService.addInteraction(.opened, repository: repository, in: context)
    }

    func moreLikeCurrent(context: ModelContext) {
        guard let repository = currentRecommendation?.repository else { return }
        PersistenceService.addInteraction(.moreLikeThis, repository: repository, in: context)
    }

    func moreLike(_ recommendation: RecommendedRepository, context: ModelContext) {
        PersistenceService.addInteraction(.moreLikeThis, repository: recommendation.repository, in: context)
    }

    func skipCurrent(context: ModelContext) {
        removeCurrent(with: .skipped, context: context)
    }

    func notInterestedCurrent(context: ModelContext) {
        removeCurrent(with: .notInterested, context: context)
    }

    func refresh(preferences: UserPreferences, context: ModelContext) async {
        await load(preferences: preferences, context: context, forceRefresh: true)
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
        currentIndex = 0
        state = recommendations.isEmpty ? .empty : .loaded
    }

    private func removeCurrent(with type: RepoInteractionType, context: ModelContext) {
        guard recommendations.indices.contains(currentIndex) else { return }
        let repository = recommendations[currentIndex].repository
        PersistenceService.addInteraction(type, repository: repository, in: context)
        recommendations.remove(at: currentIndex)

        if currentIndex >= recommendations.count {
            currentIndex = max(recommendations.count - 1, 0)
        }

        if recommendations.isEmpty {
            state = .empty
        }
    }
}
