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
    case readmeNotFound
    case readmeDecodingFailed
    case unsupportedReadmeEncoding(String)
    case markdownRenderingFailed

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
        case .readmeNotFound:
            return "This repository does not have a README available through GitHub."
        case .readmeDecodingFailed:
            return "The README could not be decoded."
        case .unsupportedReadmeEncoding(let encoding):
            return "The README uses an unsupported encoding: \(encoding)."
        case .markdownRenderingFailed:
            return "GitHub could not render this README."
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

    func fetchReadme(for repository: GitHubRepository) async throws -> String {
        try await fetchReadme(owner: repository.ownerName, repo: repository.repoName)
    }

    func fetchReadme(owner: String, repo: String) async throws -> String {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "api.github.com"
        components.path = "/repos/\(owner)/\(repo)/readme"

        guard let url = components.url else {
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
                let readme = try decoder.decode(GitHubReadmeResponse.self, from: data)
                guard readme.encoding.lowercased() == "base64" else {
                    throw GitHubAPIError.unsupportedReadmeEncoding(readme.encoding)
                }

                let cleaned = readme.content
                    .replacingOccurrences(of: "\n", with: "")
                    .replacingOccurrences(of: "\r", with: "")

                guard let decodedData = Data(base64Encoded: cleaned),
                      let text = String(data: decodedData, encoding: .utf8) else {
                    throw GitHubAPIError.readmeDecodingFailed
                }

                return Self.cleanReadme(text)
            case 403:
                throw GitHubAPIError.rateLimited
            case 404:
                throw GitHubAPIError.readmeNotFound
            default:
                throw GitHubAPIError.invalidResponse(httpResponse.statusCode)
            }
        } catch let error as GitHubAPIError {
            throw error
        } catch is DecodingError {
            throw GitHubAPIError.decodingFailed
        } catch {
            throw GitHubAPIError.offline
        }
    }

    func renderReadmeHTML(markdown: String, repository: GitHubRepository) async throws -> String {
        guard let url = URL(string: "https://api.github.com/markdown") else {
            throw GitHubAPIError.invalidURL
        }

        let body = GitHubMarkdownRenderRequest(
            text: markdown,
            mode: "gfm",
            context: "\(repository.ownerName)/\(repository.repoName)"
        )

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("GITFYP iOS", forHTTPHeaderField: "User-Agent")
        request.httpBody = try JSONEncoder().encode(body)

        do {
            let (data, response) = try await session.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw GitHubAPIError.invalidResponse(-1)
            }

            switch httpResponse.statusCode {
            case 200:
                guard let html = String(data: data, encoding: .utf8) else {
                    throw GitHubAPIError.markdownRenderingFailed
                }
                return html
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

    static func cleanReadme(_ text: String) -> String {
        var cleaned = text
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")

        if cleaned.contains("\\n"), !cleaned.contains("\n") {
            cleaned = cleaned.replacingOccurrences(of: "\\n", with: "\n")
        }

        cleaned = cleaned
            .replacingOccurrences(of: "\\\"", with: "\"")
            .replacingOccurrences(of: "\\/", with: "/")

        return cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

private struct GitHubMarkdownRenderRequest: Encodable {
    let text: String
    let mode: String
    let context: String
}
