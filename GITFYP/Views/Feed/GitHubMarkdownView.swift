//
//  GitHubMarkdownView.swift
//  GITFYP
//

import SwiftUI

struct GitHubMarkdownView: View {
    let markdown: String

    var body: some View {
        Group {
            if let attributed = try? AttributedString(markdown: markdown) {
                Text(attributed)
                    .font(.body)
                    .textSelection(.enabled)
            } else {
                Text(markdown)
                    .font(.system(.body, design: .monospaced))
                    .textSelection(.enabled)
            }
        }
        .foregroundStyle(.white.opacity(0.86))
        .lineSpacing(4)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
