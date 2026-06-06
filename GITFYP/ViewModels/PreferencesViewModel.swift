//
//  PreferencesViewModel.swift
//  GITFYP
//

import Foundation
import Combine
import SwiftData

@MainActor
final class PreferencesViewModel: ObservableObject {
    @Published var selectedLanguages: Set<String>
    @Published var selectedInterests: Set<String>
    @Published var skillLevel: SkillLevel
    @Published var goal: UserGoal
    @Published var didSave = false

    init(preferences: UserPreferences) {
        selectedLanguages = Set(preferences.selectedLanguages)
        selectedInterests = Set(preferences.selectedInterests)
        skillLevel = preferences.skillLevel
        goal = preferences.goal
    }

    func toggleLanguage(_ language: String) {
        toggle(language, in: &selectedLanguages)
    }

    func toggleInterest(_ interest: String) {
        toggle(interest, in: &selectedInterests)
    }

    func save(to preferences: UserPreferences, context: ModelContext) {
        preferences.update(
            languages: Array(selectedLanguages).sorted(),
            interests: Array(selectedInterests).sorted(),
            skillLevel: skillLevel,
            goal: goal,
            onboardingCompleted: true
        )
        try? context.save()
        didSave = true
    }

    func reset(context: ModelContext) {
        PersistenceService.reset(in: context)
    }

    private func toggle(_ value: String, in set: inout Set<String>) {
        if set.contains(value) {
            set.remove(value)
        } else {
            set.insert(value)
        }
    }
}
