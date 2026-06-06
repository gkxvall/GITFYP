//
//  RepoInteraction.swift
//  GITFYP
//

import Foundation
import SwiftData

enum RepoInteractionType: String, CaseIterable, Codable {
    case viewed
    case saved
    case skipped
    case opened
    case moreLikeThis
    case notInterested
}

@Model
final class RepoInteraction {
    var id: UUID
    var repositoryID: Int
    var fullName: String
    var language: String?
    var topics: [String]
    var typeRawValue: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        repositoryID: Int,
        fullName: String,
        language: String?,
        topics: [String],
        type: RepoInteractionType,
        createdAt: Date = .now
    ) {
        self.id = id
        self.repositoryID = repositoryID
        self.fullName = fullName
        self.language = language
        self.topics = topics
        self.typeRawValue = type.rawValue
        self.createdAt = createdAt
    }

    var type: RepoInteractionType {
        RepoInteractionType(rawValue: typeRawValue) ?? .viewed
    }
}
