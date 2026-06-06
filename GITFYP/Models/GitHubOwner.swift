//
//  GitHubOwner.swift
//  GITFYP
//

import Foundation

struct GitHubOwner: Codable, Hashable, Identifiable {
    let id: Int
    let login: String
    let avatarURL: URL?

    enum CodingKeys: String, CodingKey {
        case id
        case login
        case avatarURL = "avatar_url"
    }
}
