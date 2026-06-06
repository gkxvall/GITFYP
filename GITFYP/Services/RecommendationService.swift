//
//  RecommendationService.swift
//  GITFYP
//

import Foundation

struct RecommendationService {
    func rank(
        repositories: [GitHubRepository],
        preferences: UserPreferences,
        interactions: [RepoInteraction]
    ) -> [RecommendedRepository] {
        let blockedIDs = Set(interactions
            .filter { $0.type == .skipped || $0.type == .notInterested }
            .map(\.repositoryID))

        return repositories
            .filter { !blockedIDs.contains($0.id) }
            .map { repository in
                let result = score(repository: repository, preferences: preferences, interactions: interactions)
                return RecommendedRepository(
                    repository: repository,
                    score: result.score,
                    explanation: result.explanation
                )
            }
            .sorted { $0.score > $1.score }
    }

    func score(
        repository: GitHubRepository,
        preferences: UserPreferences,
        interactions: [RepoInteraction]
    ) -> (score: Int, explanation: String) {
        var score = 0
        var reasons: [String] = []

        if let language = repository.language,
           preferences.selectedLanguages.contains(where: { $0.caseInsensitiveCompare(language) == .orderedSame }) {
            score += 35
            reasons.append(language)
        }

        let repoTopics = Set(repository.topics.map { $0.lowercased() })
        let matchedInterests = preferences.selectedInterests.filter { interest in
            repoTopics.contains(GitHubQueryBuilder.topicSlug(interest))
                || repoTopics.contains(interest.lowercased())
                || repository.description?.localizedCaseInsensitiveContains(interest) == true
        }

        if !matchedInterests.isEmpty {
            score += min(matchedInterests.count * 12, 36)
            reasons.append(contentsOf: matchedInterests.prefix(2))
        }

        score += popularityScore(repository)
        score += activityScore(repository)

        if let description = repository.description, description.count > 50 {
            score += 8
        }

        if !repository.topics.isEmpty {
            score += 8
        }

        score += goalScore(repository, goal: preferences.goal)
        score += skillScore(repository, skillLevel: preferences.skillLevel)
        score += interactionScore(repository, interactions: interactions)

        let reasonText = explanation(
            reasons: reasons,
            preferences: preferences,
            repository: repository
        )

        return (max(score, 0), reasonText)
    }

    private func popularityScore(_ repository: GitHubRepository) -> Int {
        switch repository.stargazersCount {
        case 0..<50: return 2
        case 50..<500: return 8
        case 500..<5_000: return 14
        case 5_000..<50_000: return 20
        default: return 16
        }
    }

    private func activityScore(_ repository: GitHubRepository) -> Int {
        let days = Calendar.current.dateComponents([.day], from: repository.updatedAt, to: .now).day ?? 365
        switch days {
        case ..<7: return 18
        case 7..<30: return 14
        case 30..<120: return 8
        default: return 2
        }
    }

    private func goalScore(_ repository: GitHubRepository, goal: UserGoal) -> Int {
        let text = searchableText(repository)

        switch goal {
        case .learn:
            return text.contains("learning") || text.contains("tutorial") || text.contains("awesome") ? 16 : 6
        case .contribute:
            let issues = repository.openIssuesCount ?? 0
            return issues > 20 ? 18 : 6
        case .inspiration:
            return repository.stargazersCount > 1_000 ? 12 : 6
        case .projectIdeas:
            return text.contains("example") || text.contains("starter") || text.contains("awesome") ? 16 : 8
        case .discoverTools:
            return text.contains("tool") || text.contains("cli") || text.contains("developer-tools") ? 18 : 7
        }
    }

    private func skillScore(_ repository: GitHubRepository, skillLevel: SkillLevel) -> Int {
        let text = searchableText(repository)
        let issues = repository.openIssuesCount ?? 0

        switch skillLevel {
        case .beginner:
            var score = 0
            if repository.description?.isEmpty == false { score += 7 }
            if repository.stargazersCount < 50_000 { score += 6 }
            if text.contains("beginner") || text.contains("learning") || text.contains("example") { score += 12 }
            return score
        case .intermediate:
            return repository.stargazersCount >= 100 && issues < 600 ? 12 : 6
        case .advanced:
            return repository.stargazersCount >= 1_000 || issues >= 100 ? 14 : 6
        }
    }

    private func interactionScore(_ repository: GitHubRepository, interactions: [RepoInteraction]) -> Int {
        var score = 0
        let repoTopics = Set(repository.topics.map { $0.lowercased() })

        for interaction in interactions {
            guard interaction.repositoryID != repository.id else { continue }

            let languageMatches = interaction.language == repository.language
            let topicMatches = !repoTopics.intersection(interaction.topics.map { $0.lowercased() }).isEmpty

            switch interaction.type {
            case .saved, .moreLikeThis:
                if languageMatches { score += 8 }
                if topicMatches { score += 10 }
            case .opened:
                if languageMatches || topicMatches { score += 4 }
            case .skipped:
                if languageMatches || topicMatches { score -= 4 }
            case .notInterested:
                if languageMatches { score -= 10 }
                if topicMatches { score -= 10 }
            case .viewed:
                break
            }
        }

        return score
    }

    private func searchableText(_ repository: GitHubRepository) -> String {
        ([repository.description ?? "", repository.name] + repository.topics)
            .joined(separator: " ")
            .lowercased()
    }

    private func explanation(
        reasons: [String],
        preferences: UserPreferences,
        repository: GitHubRepository
    ) -> String {
        var uniqueReasons = Array(NSOrderedSet(array: reasons)) as? [String] ?? reasons

        if uniqueReasons.isEmpty, let language = repository.language {
            uniqueReasons.append(language)
        }

        if uniqueReasons.isEmpty {
            uniqueReasons.append("your saved preferences")
        }

        let joined = uniqueReasons.prefix(3).joined(separator: ", ")
        return "Recommended because it matches \(joined) and your goal to \(preferences.goal.rawValue.lowercased())."
    }
}
