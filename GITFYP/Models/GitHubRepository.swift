//
//  GitHubRepository.swift
//  GITFYP
//

import Foundation

struct GitHubRepository: Codable, Hashable, Identifiable {
    let id: Int
    let name: String
    let fullName: String
    let owner: GitHubOwner
    let description: String?
    let htmlURL: URL
    let stargazersCount: Int
    let forksCount: Int
    let openIssuesCount: Int?
    let watchersCount: Int?
    let license: GitHubLicense?
    let language: String?
    let topics: [String]
    let createdAt: Date?
    let updatedAt: Date
    let defaultBranch: String?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case fullName = "full_name"
        case owner
        case description
        case htmlURL = "html_url"
        case stargazersCount = "stargazers_count"
        case forksCount = "forks_count"
        case openIssuesCount = "open_issues_count"
        case watchersCount = "watchers_count"
        case license
        case language
        case topics
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case defaultBranch = "default_branch"
    }
}

struct GitHubLicense: Codable, Hashable {
    let key: String?
    let name: String?
    let spdxID: String?
    let url: URL?

    enum CodingKeys: String, CodingKey {
        case key
        case name
        case spdxID = "spdx_id"
        case url
    }
}

extension GitHubRepository {
    var ownerName: String { owner.login }
    var repoName: String { name }
    var primaryLanguage: String { language ?? "Unknown" }
    var displayUpdatedAt: String { DateFormatterHelper.relativeString(for: updatedAt) }
    var displayCreatedAt: String? {
        guard let createdAt else { return nil }
        return DateFormatterHelper.relativeString(for: createdAt)
    }
    var displayLicense: String? {
        license?.spdxID.flatMap { $0 == "NOASSERTION" ? nil : $0 } ?? license?.name
    }

}

struct RecommendedRepository: Identifiable, Hashable {
    var id: Int { repository.id }

    let repository: GitHubRepository
    let score: Int
    let explanation: String
}
