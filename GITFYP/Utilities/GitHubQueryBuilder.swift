//
//  GitHubQueryBuilder.swift
//  GITFYP
//

import Foundation

enum GitHubQueryBuilder {
    static func queries(for preferences: UserPreferences, limit: Int = 10) -> [String] {
        let languages = preferences.selectedLanguages.isEmpty ? ["Swift", "Python"] : preferences.selectedLanguages
        let topics = preferences.selectedInterests.isEmpty ? ["Open Source", "DevTools"] : preferences.selectedInterests
        let pushedDate = DateFormatterHelper.githubQueryDate()

        var queries: [String] = []

        for language in languages.prefix(4) {
            let mappedTopics = topics.prefix(4).map { topicSlug($0) }
            if mappedTopics.isEmpty {
                queries.append("language:\(githubLanguage(language)) stars:>50 pushed:>\(pushedDate)")
            } else {
                for topic in mappedTopics {
                    queries.append("language:\(githubLanguage(language)) topic:\(topic) stars:>50 pushed:>\(pushedDate)")
                }
            }
        }

        if queries.isEmpty {
            queries.append("stars:>100 pushed:>\(pushedDate)")
        }

        return Array(queries.prefix(limit))
    }

    static func topicSlug(_ topic: String) -> String {
        switch topic {
        case "AI": return "ai"
        case "Machine Learning": return "machine-learning"
        case "Web Development": return "web"
        case "Mobile Development": return "mobile"
        case "iOS": return "ios"
        case "Android": return "android"
        case "Cybersecurity": return "security"
        case "Game Development": return "game-development"
        case "Robotics": return "robotics"
        case "DevTools": return "developer-tools"
        case "Open Source": return "open-source"
        case "Data Science": return "data-science"
        case "Backend": return "backend"
        case "Frontend": return "frontend"
        case "UI/UX": return "ui"
        case "Blockchain": return "blockchain"
        default:
            return topic
                .lowercased()
                .replacingOccurrences(of: "/", with: "-")
                .replacingOccurrences(of: " ", with: "-")
        }
    }

    static func githubLanguage(_ language: String) -> String {
        switch language {
        case "C++": return "C++"
        case "C#": return "C#"
        default: return language
        }
    }
}
