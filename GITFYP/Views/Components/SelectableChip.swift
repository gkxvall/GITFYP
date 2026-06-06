//
//  SelectableChip.swift
//  GITFYP
//

import SwiftUI

struct SelectableChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.caption.weight(.bold))
                }

                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(isSelected ? Color.gitBackground : .white)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(isSelected ? Color.gitAccent : Color.gitElevated)
            .clipShape(Capsule())
            .overlay {
                Capsule()
                    .stroke(isSelected ? Color.gitAccent : Color.white.opacity(0.08), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

struct SelectableChip_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Color.gitBackground.ignoresSafeArea()
            HStack {
                SelectableChip(title: "Swift", isSelected: true) {}
                SelectableChip(title: "Python", isSelected: false) {}
            }
        }
    }
}
