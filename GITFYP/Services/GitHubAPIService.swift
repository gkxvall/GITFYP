//
//  GitHubAPIService.swift
//  GITFYP
//

import Foundation

enum GitHubAPIError: LocalizedError {
    case invalidURL
    case rateLimited
    case offline
    case invalidResponse(Int)
    case emptyResults
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The GitHub search URL could not be built."
        case .rateLimited:
            return "GitHub rate limit reached. Showing offline recommendations for now."
        case .offline:
            return "No internet connection. Showing sample repositories until you are back online."
        case .invalidResponse(let statusCode):
            return "GitHub returned an unexpected response: \(statusCode)."
        case .emptyResults:
            return "No matching repositories found. Try broadening your preferences."
        case .decodingFailed:
            return "GitHub sent data the app could not read."
        }
    }
}

final class GitHubAPIService {
    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared) {
        self.session = session
        decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
    }

    func fetchRepositories(for preferences: UserPreferences) async throws -> [GitHubRepository] {
        var repositories: [GitHubRepository] = []

        for (index, query) in GitHubQueryBuilder.queries(for: preferences).enumerated() {
            let page = (index % 3) + 1
            let batch = try await searchRepositories(query: query, page: page)
            repositories.append(contentsOf: batch)
        }

        let unique = Dictionary(grouping: repositories, by: \.id)
            .compactMap { $0.value.first }

        if unique.isEmpty {
            throw GitHubAPIError.emptyResults
        }

        return unique
    }

    func searchRepositories(query: String, page: Int = 1, perPage: Int = 18) async throws -> [GitHubRepository] {
        var components = URLComponents(string: "https://api.github.com/search/repositories")
        components?.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "sort", value: "updated"),
            URLQueryItem(name: "order", value: "desc"),
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "per_page", value: String(perPage))
        ]

        guard let url = components?.url else {
            throw GitHubAPIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("GITFYP iOS", forHTTPHeaderField: "User-Agent")

        do {
            let (data, response) = try await session.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw GitHubAPIError.invalidResponse(-1)
            }

            switch httpResponse.statusCode {
            case 200:
                do {
                    return try decoder.decode(GitHubSearchResponse.self, from: data).items
                } catch {
                    throw GitHubAPIError.decodingFailed
                }
            case 403:
                throw GitHubAPIError.rateLimited
            default:
                throw GitHubAPIError.invalidResponse(httpResponse.statusCode)
            }
        } catch let error as GitHubAPIError {
            throw error
        } catch {
            throw GitHubAPIError.offline
        }
    }
}
