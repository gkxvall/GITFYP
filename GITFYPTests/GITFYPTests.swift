//
//  GITFYPTests.swift
//  GITFYPTests
//
//  Created by gk_vall on 6.06.2026.
//

import Testing
@testable import GITFYP

struct GITFYPTests {

    @Test @MainActor func queryBuilderUsesPreferences() async throws {
        let preferences = UserPreferences(
            selectedLanguages: ["Swift"],
            selectedInterests: ["iOS"],
            skillLevel: .intermediate,
            goal: .projectIdeas,
            onboardingCompleted: true
        )

        let queries = GitHubQueryBuilder.queries(for: preferences, limit: 1)

        #expect(queries.count == 1)
        #expect(queries[0].contains("language:Swift"))
        #expect(queries[0].contains("topic:ios"))
        #expect(queries[0].contains("stars:>50"))
    }

    @Test @MainActor func recommendationRanksPreferenceMatchesFirst() async throws {
        let preferences = UserPreferences(
            selectedLanguages: ["Swift"],
            selectedInterests: ["iOS"],
            skillLevel: .beginner,
            goal: .projectIdeas,
            onboardingCompleted: true
        )
        let service = RecommendationService()

        let ranked = service.rank(
            repositories: SampleData.repositories,
            preferences: preferences,
            interactions: []
        )

        #expect(ranked.isEmpty == false)
        #expect(ranked.first?.repository.language == "Swift")
        #expect(ranked.first?.explanation.contains("Swift") == true)
    }

    @Test @MainActor func skippedRepositoriesAreFilteredOut() async throws {
        let preferences = UserPreferences(
            selectedLanguages: ["Swift"],
            selectedInterests: ["iOS"],
            skillLevel: .intermediate,
            goal: .learn,
            onboardingCompleted: true
        )
        let skipped = RepoInteraction(
            repositoryID: SampleData.repositories[0].id,
            fullName: SampleData.repositories[0].fullName,
            language: SampleData.repositories[0].language,
            topics: SampleData.repositories[0].topics,
            type: .skipped
        )

        let ranked = RecommendationService().rank(
            repositories: SampleData.repositories,
            preferences: preferences,
            interactions: [skipped]
        )

        #expect(ranked.contains { $0.repository.id == skipped.repositoryID } == false)
    }

}
