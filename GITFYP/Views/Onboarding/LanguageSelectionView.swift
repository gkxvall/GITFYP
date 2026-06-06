//
//  LanguageSelectionView.swift
//  GITFYP
//

import SwiftUI

struct LanguageSelectionView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    private let columns = [GridItem(.adaptive(minimum: 112), spacing: 10)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                stepTitle(
                    "Choose your languages",
                    subtitle: "Pick the stacks you want your feed to understand."
                )

                LazyVGrid(columns: columns, alignment: .leading, spacing: 12) {
                    ForEach(UserPreferences.allLanguages, id: \.self) { language in
                        SelectableChip(
                            title: language,
                            isSelected: viewModel.selectedLanguages.contains(language)
                        ) {
                            viewModel.toggleLanguage(language)
                        }
                    }
                }
            }
            .padding(.top, 28)
        }
        .scrollIndicators(.hidden)
    }
}
