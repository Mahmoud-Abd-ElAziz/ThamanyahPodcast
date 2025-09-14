//
//  MockSearchUseCase.swift
//  ThamanyahPodcastTests
//
//  Created by Mahmoud Abd ElAziz on 13/09/2025.
//

import Foundation
@testable import ThamanyahPodcast

final class MockSearchUseCase: SearchUseCase {
    private(set) var calls: [String] = []
    var resultsQueue: [Result<HomeFeed, Error>] = []
    var delayMs: UInt64 = 0

    init(results: [Result<HomeFeed, Error>] = [], delayMs: UInt64 = 0) {
        self.resultsQueue = results
        self.delayMs = delayMs
    }

    func execute(query: String) async throws -> HomeFeed {
        calls.append(query)
        if delayMs > 0 { try? await Task.sleep(nanoseconds: delayMs * 1_000_000) }
        guard !resultsQueue.isEmpty else { throw TestError.noResult }
        switch resultsQueue.removeFirst() {
        case .success(let v): return v
        case .failure(let e): throw e
        }
    }
}
