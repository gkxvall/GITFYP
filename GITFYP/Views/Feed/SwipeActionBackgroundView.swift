//
//  SwipeActionBackgroundView.swift
//  GITFYP
//

import SwiftUI

struct SwipeActionBackgroundView: View {
    let offset: CGFloat

    var body: some View {
        HStack {
            if offset > 0 {
                label(title: "More", systemImage: "book.pages.fill", alignment: .leading)
                    .foregroundStyle(.white)
                    .padding(.leading, 28)
                Spacer()
            } else if offset < 0 {
                Spacer()
                label(title: "Save", systemImage: "bookmark.fill", alignment: .trailing)
                    .foregroundStyle(.white)
                    .padding(.trailing, 28)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(offset > 0 ? Color.gitAccent : Color.gitSuccess)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .opacity(min(abs(offset) / 90, 1))
    }

    private func label(title: String, systemImage: String, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 8) {
            Image(systemName: systemImage)
                .font(.title2.weight(.semibold))
            Text(title)
                .font(.headline.weight(.semibold))
        }
    }
}
