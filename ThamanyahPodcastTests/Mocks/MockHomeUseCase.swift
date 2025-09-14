//
//  MockHomeUseCase.swift
//  ThamanyahPodcastTests
//
//  Created by Mahmoud Abd ElAziz on 13/09/2025.
//

import Foundation
@testable import ThamanyahPodcast

enum TestError: Error {
    case noResult, forced
}

final class MockHomeUseCase: HomeUseCase {
    private(set) var calls: [Bool] = []
    var resultsQueue: [Result<HomeFeed, Error>] = []
    
    init(results: [Result<HomeFeed, Error>] = []) {
        self.resultsQueue = results
    }
    
    func execute(reset: Bool) async throws -> HomeFeed {
        calls.append(reset)
        guard !resultsQueue.isEmpty else {
            throw TestError.noResult
        }
        let next = resultsQueue.removeFirst()
        switch next {
          case .success(let v): return v
          case .failure(let e): throw e
        }
    }
}
