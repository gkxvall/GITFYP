//
//  PersistenceService.swift
//  GITFYP
//

import Foundation
import SwiftData

enum PersistenceService {
    @MainActor
    static func fetchInteractions(in context: ModelContext) -> [RepoInteraction] {
        let descriptor = FetchDescriptor<RepoInteraction>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        return (try? context.fetch(descriptor)) ?? []
    }

    @MainActor
    static func fetchSavedRepositories(in context: ModelContext) -> [SavedRepository] {
        let descriptor = FetchDescriptor<SavedRepository>(sortBy: [SortDescriptor(\.savedAt, order: .reverse)])
        return (try? context.fetch(descriptor)) ?? []
    }

    @MainActor
    static func isSaved(_ repository: GitHubRepository, in context: ModelContext) -> Bool {
        let repositoryID = repository.id
        let descriptor = FetchDescriptor<SavedRepository>(
            predicate: #Predicate { $0.repositoryID == repositoryID }
        )
        return ((try? context.fetch(descriptor)) ?? []).isEmpty == false
    }

    @MainActor
    static func save(_ repository: GitHubRepository, in context: ModelContext) {
        guard !isSaved(repository, in: context) else { return }
        context.insert(SavedRepository(repository: repository))
        addInteraction(.saved, repository: repository, in: context)
    }

    @MainActor
    @discardableResult
    static func toggleSaved(_ repository: GitHubRepository, in context: ModelContext) -> Bool {
        if removeSaved(repository, in: context) {
            return false
        }

        save(repository, in: context)
        return true
    }

    @MainActor
    @discardableResult
    static func removeSaved(_ repository: GitHubRepository, in context: ModelContext) -> Bool {
        let repositoryID = repository.id
        let descriptor = FetchDescriptor<SavedRepository>(
            predicate: #Predicate { $0.repositoryID == repositoryID }
        )
        let savedRepositories = (try? context.fetch(descriptor)) ?? []
        guard !savedRepositories.isEmpty else { return false }

        for savedRepository in savedRepositories {
            context.delete(savedRepository)
        }
        try? context.save()
        return true
    }

    @MainActor
    static func removeSaved(_ savedRepository: SavedRepository, in context: ModelContext) {
        context.delete(savedRepository)
        try? context.save()
    }

    @MainActor
    static func addInteraction(
        _ type: RepoInteractionType,
        repository: GitHubRepository,
        in context: ModelContext
    ) {
        let interaction = RepoInteraction(
            repositoryID: repository.id,
            fullName: repository.fullName,
            language: repository.language,
            topics: repository.topics,
            type: type
        )
        context.insert(interaction)
        try? context.save()
    }

    @MainActor
    static func reset(in context: ModelContext) {
        for item in fetchSavedRepositories(in: context) {
            context.delete(item)
        }

        for interaction in fetchInteractions(in: context) {
            context.delete(interaction)
        }

        let descriptor = FetchDescriptor<UserPreferences>()
        let preferences = (try? context.fetch(descriptor)) ?? []
        for preference in preferences {
            context.delete(preference)
        }

        try? context.save()
    }
}
