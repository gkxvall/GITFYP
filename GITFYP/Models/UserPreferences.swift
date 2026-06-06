//
//  UserPreferences.swift
//  GITFYP
//

import Foundation
import SwiftData

enum SkillLevel: String, CaseIterable, Identifiable, Codable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"

    var id: String { rawValue }
}

enum UserGoal: String, CaseIterable, Identifiable, Codable {
    case learn = "Learn"
    case contribute = "Contribute"
    case inspiration = "Find Inspiration"
    case projectIdeas = "Find Project Ideas"
    case discoverTools = "Discover Tools"

    var id: String { rawValue }
}

@Model
final class UserPreferences {
    var id: UUID
    var selectedLanguages: [String]
    var selectedInterests: [String]
    var skillLevelRawValue: String
    var goalRawValue: String
    var onboardingCompleted: Bool
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        selectedLanguages: [String] = [],
        selectedInterests: [String] = [],
        skillLevel: SkillLevel = .beginner,
        goal: UserGoal = .learn,
        onboardingCompleted: Bool = false,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.selectedLanguages = selectedLanguages
        self.selectedInterests = selectedInterests
        self.skillLevelRawValue = skillLevel.rawValue
        self.goalRawValue = goal.rawValue
        self.onboardingCompleted = onboardingCompleted
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var skillLevel: SkillLevel {
        get { SkillLevel(rawValue: skillLevelRawValue) ?? .beginner }
        set {
            skillLevelRawValue = newValue.rawValue
            updatedAt = .now
        }
    }

    var goal: UserGoal {
        get { UserGoal(rawValue: goalRawValue) ?? .learn }
        set {
            goalRawValue = newValue.rawValue
            updatedAt = .now
        }
    }

    func update(
        languages: [String],
        interests: [String],
        skillLevel: SkillLevel,
        goal: UserGoal,
        onboardingCompleted: Bool
    ) {
        selectedLanguages = languages
        selectedInterests = interests
        self.skillLevel = skillLevel
        self.goal = goal
        self.onboardingCompleted = onboardingCompleted
        updatedAt = .now
    }
}

extension UserPreferences {
    static let allLanguages = [
        "Swift", "Python", "JavaScript", "TypeScript", "Java", "Kotlin",
        "C++", "C#", "Go", "Rust", "PHP", "Ruby", "Dart"
    ]

    static let allInterests = [
        "AI", "Machine Learning", "Web Development", "Mobile Development",
        "iOS", "Android", "Cybersecurity", "Game Development", "Robotics",
        "DevTools", "Open Source", "Data Science", "Backend", "Frontend",
        "UI/UX", "Blockchain"
    ]
}
