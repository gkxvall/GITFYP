//
//  SavedRepository.swift
//  GITFYP
//

import Foundation
import SwiftData

@Model
final class SavedRepository {
    @Attribute(.unique) var repositoryID: Int
    var name: String
    var fullName: String
    var ownerLogin: String
    var descriptionText: String?
    var htmlURLString: String
    var stargazersCount: Int
    var forksCount: Int
    var openIssuesCount: Int?
    var language: String?
    var topics: [String]
    var updatedAt: Date
    var savedAt: Date

    init(repository: GitHubRepository, savedAt: Date = .now) {
        self.repositoryID = repository.id
        self.name = repository.name
        self.fullName = repository.fullName
        self.ownerLogin = repository.owner.login
        self.descriptionText = repository.description
        self.htmlURLString = repository.htmlURL.absoluteString
        self.stargazersCount = repository.stargazersCount
        self.forksCount = repository.forksCount
        self.openIssuesCount = repository.openIssuesCount
        self.language = repository.language
        self.topics = repository.topics
        self.updatedAt = repository.updatedAt
        self.savedAt = savedAt
    }

    var htmlURL: URL {
        URL(string: htmlURLString) ?? URL(string: "https://github.com")!
    }

    var asRepository: GitHubRepository {
        GitHubRepository(
            id: repositoryID,
            name: name,
            fullName: fullName,
            owner: GitHubOwner(id: repositoryID, login: ownerLogin, avatarURL: nil),
            description: descriptionText,
            htmlURL: htmlURL,
            stargazersCount: stargazersCount,
            forksCount: forksCount,
            openIssuesCount: openIssuesCount,
            watchersCount: nil,
            license: nil,
            language: language,
            topics: topics,
            createdAt: nil,
            updatedAt: updatedAt,
            defaultBranch: nil
        )
    }
}
