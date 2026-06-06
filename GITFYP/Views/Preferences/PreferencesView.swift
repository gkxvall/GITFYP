//
//  PreferencesView.swift
//  GITFYP
//

import SwiftData
import SwiftUI

struct PreferencesView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel: PreferencesViewModel
    @State private var showResetConfirmation = false

    let preferences: UserPreferences

    init(preferences: UserPreferences) {
        self.preferences = preferences
        _viewModel = StateObject(wrappedValue: PreferencesViewModel(preferences: preferences))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    profileHeader

                    chipSection(
                        title: "Languages",
                        items: UserPreferences.allLanguages,
                        selected: viewModel.selectedLanguages,
                        toggle: viewModel.toggleLanguage
                    )

                    chipSection(
                        title: "Interests",
                        items: UserPreferences.allInterests,
                        selected: viewModel.selectedInterests,
                        toggle: viewModel.toggleInterest
                    )

                    pickerSection

                    appInfo

                    Button(role: .destructive) {
                        showResetConfirmation = true
                    } label: {
                        Label("Reset Onboarding", systemImage: "arrow.counterclockwise")
                            .font(.headline.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.gitDanger)
                }
                .padding(16)
            }
            .background(Color.gitBackground.ignoresSafeArea())
            .navigationTitle("Profile")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.save(to: preferences, context: modelContext)
                    } label: {
                        Label("Save", systemImage: "checkmark")
                    }
                    .foregroundStyle(Color.gitAccent)
                    .disabled(viewModel.selectedLanguages.isEmpty || viewModel.selectedInterests.isEmpty)
                }
            }
            .toolbarBackground(Color.gitBackground.opacity(0.9), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .confirmationDialog(
                "Reset preferences and saved repositories?",
                isPresented: $showResetConfirmation,
                titleVisibility: .visible
            ) {
                Button("Reset Everything", role: .destructive) {
                    viewModel.reset(context: modelContext)
                }
                Button("Cancel", role: .cancel) {}
            }
            .alert("Preferences saved", isPresented: $viewModel.didSave) {
                Button("OK", role: .cancel) {}
            }
        }
    }

    private var profileHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: "terminal.fill")
                    .font(.title2)
                    .foregroundStyle(Color.gitBackground)
                    .frame(width: 52, height: 52)
                    .background(Color.gitAccent)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                VStack(alignment: .leading, spacing: 3) {
                    Text("GITFYP")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                    Text("Your GitHub For You Page")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.62))
                }
            }

            Text("Fine-tune the signals that shape your repository feed.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.62))
        }
        .padding(18)
        .background(LinearGradient.gitCard)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private func chipSection(
        title: String,
        items: [String],
        selected: Set<String>,
        toggle: @escaping (String) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline.bold())
                .foregroundStyle(.white)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 116), spacing: 10)], alignment: .leading, spacing: 10) {
                ForEach(items, id: \.self) { item in
                    SelectableChip(title: item, isSelected: selected.contains(item)) {
                        toggle(item)
                    }
                }
            }
        }
    }

    private var pickerSection: some View {
        VStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Skill Level")
                    .font(.headline.bold())
                    .foregroundStyle(.white)

                Picker("Skill Level", selection: $viewModel.skillLevel) {
                    ForEach(SkillLevel.allCases) { level in
                        Text(level.rawValue).tag(level)
                    }
                }
                .pickerStyle(.segmented)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Main Goal")
                    .font(.headline.bold())
                    .foregroundStyle(.white)

                Picker("Main Goal", selection: $viewModel.goal) {
                    ForEach(UserGoal.allCases) { goal in
                        Text(goal.rawValue).tag(goal)
                    }
                }
                .pickerStyle(.menu)
                .tint(.gitAccent)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(16)
        .background(Color.gitSurface)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private var appInfo: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("App Info")
                .font(.headline.bold())
                .foregroundStyle(.white)

            infoRow("Name", value: "GITFYP")
            infoRow("Tagline", value: "Your GitHub For You Page")
            infoRow("Version", value: "1.0")
        }
        .padding(16)
        .background(Color.gitSurface)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private func infoRow(_ title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.white.opacity(0.55))
            Spacer()
            Text(value)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
        }
        .font(.subheadline)
    }
}

struct PreferencesView_Previews: PreviewProvider {
    static var previews: some View {
        PreferencesView(preferences: UserPreferences(
            selectedLanguages: ["Swift", "Python"],
            selectedInterests: ["iOS", "AI"],
            skillLevel: .intermediate,
            goal: .projectIdeas,
            onboardingCompleted: true
        ))
        .modelContainer(SampleData.previewContainer)
    }
}
