//
//  RepoDetailViewModel.swift
//  GITFYP
//

import Combine
import Foundation

@MainActor
final class RepoDetailViewModel: ObservableObject {
    @Published private(set) var readmeText = ""
    @Published private(set) var readmeHTML = ""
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
            readmeText = GitHubAPIService.cleanReadme(text)
            if readmeText.isEmpty {
                readmeError = "This README is empty."
            } else {
                readmeHTML = await renderHTML(for: readmeText)
            }
        } catch {
            readmeError = error.localizedDescription
        }

        isLoadingReadme = false
    }

    func retryReadme() async {
        readmeText = ""
        readmeHTML = ""
        readmeError = nil
        await loadReadme()
    }

    private func renderHTML(for markdown: String) async -> String {
        do {
            let renderedHTML = try await apiService.renderReadmeHTML(
                markdown: markdown,
                repository: repository
            )
            return ReadmeRenderer.htmlDocument(
                renderedHTML: renderedHTML,
                markdown: markdown,
                repository: repository
            )
        } catch {
            return ReadmeRenderer.fallbackHTMLDocument(
                markdown: markdown,
                repository: repository
            )
        }
    }
}
