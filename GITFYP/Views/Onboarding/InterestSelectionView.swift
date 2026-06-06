//
//  InterestSelectionView.swift
//  GITFYP
//

import SwiftUI

struct InterestSelectionView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    private let columns = [GridItem(.adaptive(minimum: 132), spacing: 10)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                stepTitle(
                    "Tune your interests",
                    subtitle: "Topics become GitHub search signals and recommendation boosts."
                )

                LazyVGrid(columns: columns, alignment: .leading, spacing: 12) {
                    ForEach(UserPreferences.allInterests, id: \.self) { interest in
                        SelectableChip(
                            title: interest,
                            isSelected: viewModel.selectedInterests.contains(interest)
                        ) {
                            viewModel.toggleInterest(interest)
                        }
                    }
                }
            }
            .padding(.top, 28)
        }
        .scrollIndicators(.hidden)
    }
}
