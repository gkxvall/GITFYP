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
    let language: String?
    let topics: [String]
    let updatedAt: Date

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
        case language
        case topics
        case updatedAt = "updated_at"
    }
}

struct RecommendedRepository: Identifiable, Hashable {
    var id: Int { repository.id }

    let repository: GitHubRepository
    let score: Int
    let explanation: String
}
