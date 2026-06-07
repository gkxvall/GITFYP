//
//  SavedReposViewModel.swift
//  GITFYP
//

import Foundation
import Combine
import SwiftData

@MainActor
final class SavedReposViewModel: ObservableObject {
    @Published private(set) var repositories: [SavedRepository] = []

    func load(context: ModelContext) {
        repositories = PersistenceService.fetchSavedRepositories(in: context)
    }

    func remove(_ repository: SavedRepository, context: ModelContext) {
        PersistenceService.removeSaved(repository, in: context)
        load(context: context)
    }

    func remove(_ repository: GitHubRepository, context: ModelContext) {
        _ = PersistenceService.removeSaved(repository, in: context)
        load(context: context)
    }
}
