//
//  OnboardingViewModel.swift
//  GITFYP
//

import Foundation
import Combine
import SwiftData

@MainActor
final class OnboardingViewModel: ObservableObject {
    @Published var selectedLanguages: Set<String> = []
    @Published var selectedInterests: Set<String> = []
    @Published var skillLevel: SkillLevel = .beginner
    @Published var goal: UserGoal = .learn
    @Published var step = 0

    let totalSteps = 4

    var canContinue: Bool {
        switch step {
        case 0: !selectedLanguages.isEmpty
        case 1: !selectedInterests.isEmpty
        default: true
        }
    }

    func toggleLanguage(_ language: String) {
        toggle(language, in: &selectedLanguages)
    }

    func toggleInterest(_ interest: String) {
        toggle(interest, in: &selectedInterests)
    }

    func advance() {
        guard canContinue else { return }
        step = min(step + 1, totalSteps - 1)
    }

    func goBack() {
        step = max(step - 1, 0)
    }

    func complete(in context: ModelContext) {
        let preferences = UserPreferences(
            selectedLanguages: Array(selectedLanguages).sorted(),
            selectedInterests: Array(selectedInterests).sorted(),
            skillLevel: skillLevel,
            goal: goal,
            onboardingCompleted: true
        )
        context.insert(preferences)
        try? context.save()
    }

    private func toggle(_ value: String, in set: inout Set<String>) {
        if set.contains(value) {
            set.remove(value)
        } else {
            set.insert(value)
        }
    }
}
