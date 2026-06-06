//
//  RepoDetailViewModel.swift
//  GITFYP
//

import Combine
import Foundation

@MainActor
final class RepoDetailViewModel: ObservableObject {
    @Published private(set) var readmeText = ""
    @Published private(set) var isLoadingReadme = false
    @Published private(set) var readmeError: String?

    let recommendation: RecommendedRepository
    private let apiService: GitHubAPIService

    init(recommendation: RecommendedRepository, apiService: GitHubAPIService? = nil) {
        self.recommendation = recommendation
        self.apiService = apiService ?? GitHubAPIService()
    }

    var repository: GitHubRepository {
        recommendation.repository
    }

    func loadReadme() async {
        guard readmeText.isEmpty, !isLoadingReadme else { return }

        isLoadingReadme = true
        readmeError = nil

        do {
            let text = try await apiService.fetchReadme(for: repository)
            readmeText = text.trimmingCharacters(in: .whitespacesAndNewlines)
            if readmeText.isEmpty {
                readmeError = "This README is empty."
            }
        } catch {
            readmeError = error.localizedDescription
        }

        isLoadingReadme = false
    }
}
