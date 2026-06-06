//
//  OnboardingView.swift
//  GITFYP
//

import SwiftData
import SwiftUI

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = OnboardingViewModel()

    var body: some View {
        VStack(spacing: 0) {
            header

            TabView(selection: $viewModel.step) {
                LanguageSelectionView(viewModel: viewModel)
                    .tag(0)

                InterestSelectionView(viewModel: viewModel)
                    .tag(1)

                SkillLevelSelectionView(viewModel: viewModel)
                    .tag(2)

                GoalSelectionView(viewModel: viewModel)
                    .tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            controls
        }
        .padding(.horizontal, 22)
        .padding(.top, 18)
        .background {
            ZStack {
                Color.gitBackground.ignoresSafeArea()
                LinearGradient.gitGlow
                    .opacity(0.9)
                    .ignoresSafeArea()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("GITFYP")
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)

                    Text("Your GitHub For You Page")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white.opacity(0.62))
                }

                Spacer()

                Text("\(viewModel.step + 1)/\(viewModel.totalSteps)")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.gitBackground)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.gitAccent)
                    .clipShape(Capsule())
            }

            ProgressView(value: Double(viewModel.step + 1), total: Double(viewModel.totalSteps))
                .tint(.gitAccent)
        }
        .padding(.bottom, 14)
    }

    private var controls: some View {
        HStack(spacing: 14) {
            if viewModel.step > 0 {
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                        viewModel.goBack()
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline.weight(.bold))
                        .frame(width: 48, height: 48)
                        .background(Color.gitElevated)
                        .foregroundStyle(.white)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }

            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                    if viewModel.step == viewModel.totalSteps - 1 {
                        viewModel.complete(in: modelContext)
                    } else {
                        viewModel.advance()
                    }
                }
            } label: {
                HStack {
                    Text(viewModel.step == viewModel.totalSteps - 1 ? "Start Discovering" : "Continue")
                    Image(systemName: "arrow.right")
                }
                .font(.headline.weight(.bold))
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(viewModel.canContinue ? Color.gitAccent : Color.gitElevated)
                .foregroundStyle(viewModel.canContinue ? Color.gitBackground : Color.white.opacity(0.4))
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .disabled(!viewModel.canContinue)
        }
        .padding(.bottom, 22)
    }
}

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView()
            .modelContainer(SampleData.previewContainer)
    }
}
