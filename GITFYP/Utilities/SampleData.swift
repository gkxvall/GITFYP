//
//  SampleData.swift
//  GITFYP
//

import Foundation
import SwiftData

enum SampleData {
    static let repositories: [GitHubRepository] = [
        GitHubRepository(
            id: 101,
            name: "swift-algorithms",
            fullName: "apple/swift-algorithms",
            owner: GitHubOwner(id: 10639145, login: "apple", avatarURL: nil),
            description: "Commonly used sequence and collection algorithms for Swift developers.",
            htmlURL: URL(string: "https://github.com/apple/swift-algorithms")!,
            stargazersCount: 6500,
            forksCount: 520,
            openIssuesCount: 36,
            language: "Swift",
            topics: ["swift", "algorithms", "package-manager", "open-source"],
            updatedAt: Calendar.current.date(byAdding: .day, value: -8, to: .now) ?? .now
        ),
        GitHubRepository(
            id: 102,
            name: "supabase",
            fullName: "supabase/supabase",
            owner: GitHubOwner(id: 54469796, login: "supabase", avatarURL: nil),
            description: "The open source Firebase alternative with Postgres, auth, storage, and realtime APIs.",
            htmlURL: URL(string: "https://github.com/supabase/supabase")!,
            stargazersCount: 82000,
            forksCount: 7600,
            openIssuesCount: 390,
            language: "TypeScript",
            topics: ["backend", "database", "postgres", "developer-tools"],
            updatedAt: Calendar.current.date(byAdding: .day, value: -1, to: .now) ?? .now
        ),
        GitHubRepository(
            id: 103,
            name: "transformers",
            fullName: "huggingface/transformers",
            owner: GitHubOwner(id: 25720743, login: "huggingface", avatarURL: nil),
            description: "State-of-the-art machine learning models for PyTorch, TensorFlow, and JAX.",
            htmlURL: URL(string: "https://github.com/huggingface/transformers")!,
            stargazersCount: 145000,
            forksCount: 29000,
            openIssuesCount: 880,
            language: "Python",
            topics: ["ai", "machine-learning", "nlp", "data-science"],
            updatedAt: Calendar.current.date(byAdding: .day, value: -2, to: .now) ?? .now
        ),
        GitHubRepository(
            id: 104,
            name: "awesome-ios",
            fullName: "vsouza/awesome-ios",
            owner: GitHubOwner(id: 484903, login: "vsouza", avatarURL: nil),
            description: "A curated list of awesome iOS ecosystem libraries and resources.",
            htmlURL: URL(string: "https://github.com/vsouza/awesome-ios")!,
            stargazersCount: 47000,
            forksCount: 6800,
            openIssuesCount: 12,
            language: "Swift",
            topics: ["ios", "swift", "mobile", "open-source"],
            updatedAt: Calendar.current.date(byAdding: .day, value: -21, to: .now) ?? .now
        ),
        GitHubRepository(
            id: 105,
            name: "rustlings",
            fullName: "rust-lang/rustlings",
            owner: GitHubOwner(id: 5430905, login: "rust-lang", avatarURL: nil),
            description: "Small exercises to get you used to reading and writing Rust code.",
            htmlURL: URL(string: "https://github.com/rust-lang/rustlings")!,
            stargazersCount: 59000,
            forksCount: 11000,
            openIssuesCount: 72,
            language: "Rust",
            topics: ["rust", "learning", "beginner-friendly", "exercises"],
            updatedAt: Calendar.current.date(byAdding: .day, value: -4, to: .now) ?? .now
        )
    ]

    @MainActor
    static var previewContainer: ModelContainer {
        let schema = Schema([UserPreferences.self, SavedRepository.self, RepoInteraction.self])
        let container = try! ModelContainer(
            for: schema,
            configurations: ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        )
        let preferences = UserPreferences(
            selectedLanguages: ["Swift", "Python"],
            selectedInterests: ["iOS", "AI", "Open Source"],
            skillLevel: .intermediate,
            goal: .projectIdeas,
            onboardingCompleted: true
        )
        container.mainContext.insert(preferences)
        container.mainContext.insert(SavedRepository(repository: repositories[0]))
        return container
    }
}
