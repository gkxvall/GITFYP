//
//  CommentSheetView.swift
//  GITFYP
//

import SwiftUI

struct CommentSheetView: View {
    let repository: GitHubRepository
    @State private var privateNote = ""

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(repository.fullName)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.gitAccent)

                    Text("Comments are coming soon.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.78))
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Private note")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.gitMutedText)

                    TextField("Jot down a thought for later", text: $privateNote, axis: .vertical)
                        .lineLimit(4...8)
                        .textFieldStyle(.plain)
                        .padding(12)
                        .foregroundStyle(.white)
                        .background(Color.gitSurface)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(Color.gitBorder, lineWidth: 1)
                        }
                }

                Text("Notes are local-only for this placeholder and are not persisted yet.")
                    .font(.caption)
                    .foregroundStyle(Color.gitMutedText)

                Spacer()
            }
            .padding(16)
            .background(Color.gitBackground.ignoresSafeArea())
            .navigationTitle("Comments")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
