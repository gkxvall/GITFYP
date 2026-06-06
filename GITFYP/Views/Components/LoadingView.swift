//
//  LoadingView.swift
//  GITFYP
//

import SwiftUI

struct LoadingView: View {
    var title = "Curating repositories"
    var subtitle = "Scoring GitHub projects against your preferences."

    var body: some View {
        VStack(spacing: 18) {
            ProgressView()
                .tint(.gitAccent)
                .scaleEffect(1.2)

            VStack(spacing: 6) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)

                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.58))
                    .multilineTextAlignment(.center)
            }
        }
        .padding(28)
    }
}

struct LoadingView_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Color.gitBackground.ignoresSafeArea()
            LoadingView()
        }
    }
}
