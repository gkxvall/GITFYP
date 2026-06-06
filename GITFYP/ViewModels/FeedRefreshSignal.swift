//
//  FeedRefreshSignal.swift
//  GITFYP
//

import Combine
import Foundation

@MainActor
final class FeedRefreshSignal: ObservableObject {
    @Published private(set) var value = UUID()

    func send() {
        value = UUID()
    }
}
