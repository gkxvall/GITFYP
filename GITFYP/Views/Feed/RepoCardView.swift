//
//  RepoCardView.swift
//  GITFYP
//

import SwiftUI

struct RepoCardView: View {
    let recommendation: RecommendedRepository
    let onSave: () -> Void
    let onSkip: () -> Void
    let onOpen: () -> Void
    let onMoreLikeThis: () -> Void
    let onNotInterested: () -> Void
    let onDetails: () -> Void

    private var repository: GitHubRepository { recommendation.repository }

    var body: some View {
        ZStack {
            Color.gitBackground.ignoresSafeArea()

            LinearGradient.gitGlow
                .opacity(0.55)
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                Spacer(minLength: 96)

                VStack(alignment: .leading, spacing: 18) {
                    header
                    description
                    stats
                    topics
                    reason
                }
                .padding(22)
                .background(LinearGradient.gitCard)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.42), radius: 28, x: 0, y: 18)
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }

            HStack {
                Spacer()
                RepoActionButtonsView(
                    onSave: onSave,
                    onSkip: onSkip,
                    onOpen: onOpen,
                    onMoreLikeThis: onMoreLikeThis,
                    onNotInterested: onNotInterested,
                    onDetails: onDetails
                )
                .padding(.trailing, 18)
                .padding(.bottom, 36)
            }
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(repository.name)
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(3)
                        .minimumScaleFactor(0.72)

                    Label(repository.owner.login, systemImage: "person.crop.square")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.62))
                }

                Spacer()

                VStack(spacing: 2) {
                    Text("\(recommendation.score)")
                        .font(.title2.bold())
                        .foregroundStyle(Color.gitAccent)
                    Text("score")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white.opacity(0.5))
                }
                .frame(width: 64, height: 64)
                .background(Color.gitAccent.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }

            if let language = repository.language {
                Label(language, systemImage: "chevron.left.forwardslash.chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.gitBackground)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(Color.gitAccent)
                    .clipShape(Capsule())
            }
        }
    }

    private var description: some View {
        Text(repository.description ?? "No description yet, but the metadata suggests it is worth a look.")
            .font(.body)
            .lineSpacing(4)
            .foregroundStyle(.white.opacity(0.78))
            .lineLimit(5)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var stats: some View {
        HStack(spacing: 12) {
            stat("star.fill", value: repository.stargazersCount.formatted())
            stat("tuningfork", value: repository.forksCount.formatted())
            stat("smallcircle.filled.circle", value: (repository.openIssuesCount ?? 0).formatted())
            stat("clock.fill", value: DateFormatterHelper.relativeString(for: repository.updatedAt))
        }
    }

    private func stat(_ image: String, value: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: image)
                .font(.caption)
                .foregroundStyle(Color.gitAccent)

            Text(value)
                .font(.caption.weight(.bold))
                .foregroundStyle(.white.opacity(0.75))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 9)
        .background(Color.white.opacity(0.055))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private var topics: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                ForEach(repository.topics.prefix(8), id: \.self) { topic in
                    Text(topic)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.78))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(Color.white.opacity(0.07))
                        .clipShape(Capsule())
                }
            }
        }
        .scrollIndicators(.hidden)
    }

    private var reason: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "sparkles")
                .foregroundStyle(Color.gitAccent)
                .font(.headline)

            Text(recommendation.explanation)
                .font(.footnote.weight(.medium))
                .foregroundStyle(.white.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .background(Color.gitAccent.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

struct RepoCardView_Previews: PreviewProvider {
    static var previews: some View {
        RepoCardView(
            recommendation: RecommendedRepository(
                repository: SampleData.repositories[0],
                score: 92,
                explanation: "Recommended because it matches Swift, iOS, and your goal to find project ideas."
            ),
            onSave: {},
            onSkip: {},
            onOpen: {},
            onMoreLikeThis: {},
            onNotInterested: {},
            onDetails: {}
        )
    }
}
