//
//  LoadingView.swift
//  GITFYP
//

import SwiftUI

struct LoadingView: View {
    var title = "Curating repositories"
    var subtitle = "Scoring GitHub projects against your preferences."

    @State private var isPulsing = false

    var body: some View {
        ScrollView(.vertical) {
            LazyVStack(spacing: 0) {
                ForEach(0..<5, id: \.self) { index in
                    SkeletonRepoCard(seed: index)

                    Divider()
                        .overlay(Color.gitBorder)
                }
            }
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .background(Color.gitBackground)
        .opacity(isPulsing ? 0.58 : 1)
        .animation(
            .easeInOut(duration: 0.9).repeatForever(autoreverses: true),
            value: isPulsing
        )
        .task {
            isPulsing = true
        }
        .accessibilityLabel("\(title). \(subtitle)")
    }
}

private struct SkeletonRepoCard: View {
    let seed: Int

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(Color.gitElevated)
                .frame(width: 42, height: 42)

            VStack(alignment: .leading, spacing: 10) {
                header
                line(width: titleWidth, height: 20, cornerRadius: 5)
                description
                topics
                stats
                actions
                    .padding(.top, 2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.gitBackground)
    }

    private var header: some View {
        HStack(spacing: 8) {
            line(width: ownerWidth, height: 16, cornerRadius: 4)

            Spacer(minLength: 8)

            pill(width: 58, height: 24)

            if seed % 2 == 0 {
                pill(width: 62, height: 24)
            }
        }
    }

    private var description: some View {
        VStack(alignment: .leading, spacing: 7) {
            line(width: nil, height: 15, cornerRadius: 4)
            line(width: nil, height: 15, cornerRadius: 4)
            line(width: descriptionTailWidth, height: 15, cornerRadius: 4)
        }
    }

    private var topics: some View {
        HStack(spacing: 5) {
            pill(width: 78, height: 28)
            pill(width: 88, height: 28)
            pill(width: 74, height: 28)
            pill(width: 42, height: 28)
        }
    }

    private var stats: some View {
        HStack(spacing: 0) {
            line(width: 64, height: 15, cornerRadius: 4)
                .frame(maxWidth: .infinity, alignment: .leading)

            Spacer(minLength: 8)

            line(width: 44, height: 15, cornerRadius: 4)
                .frame(maxWidth: .infinity, alignment: .center)

            Spacer(minLength: 8)

            line(width: 44, height: 15, cornerRadius: 4)
                .frame(maxWidth: .infinity, alignment: .center)

            Spacer(minLength: 8)

            line(width: 36, height: 15, cornerRadius: 4)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.top, 2)
    }

    private var actions: some View {
        HStack(spacing: 0) {
            ForEach(0..<5, id: \.self) { index in
                Circle()
                    .fill(Color.gitElevated)
                    .frame(width: 19, height: 19)
                    .frame(width: 38, height: 30)

                if index < 4 {
                    Spacer(minLength: 10)
                }
            }
        }
        .padding(.top, 4)
    }

    private func line(width: CGFloat?, height: CGFloat, cornerRadius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(Color.gitElevated)
            .frame(width: width, height: height)
    }

    private func pill(width: CGFloat, height: CGFloat) -> some View {
        Capsule()
            .fill(Color.gitSurface)
            .overlay {
                Capsule().stroke(Color.gitBorder.opacity(0.72), lineWidth: 1)
            }
            .frame(width: width, height: height)
    }

    private var ownerWidth: CGFloat {
        [108, 86, 128, 96, 116][seed % 5]
    }

    private var titleWidth: CGFloat {
        [210, 168, 238, 190, 222][seed % 5]
    }

    private var descriptionTailWidth: CGFloat {
        [188, 230, 154, 206, 174][seed % 5]
    }
}

struct LoadingView_Previews: PreviewProvider {
    static var previews: some View {
        LoadingView()
            .background(Color.gitBackground)
    }
}
