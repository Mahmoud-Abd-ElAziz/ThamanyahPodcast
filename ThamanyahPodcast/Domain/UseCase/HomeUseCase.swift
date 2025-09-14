//
//  HomeUseCase.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 12/09/2025.
//

import Foundation

protocol HomeUseCase {
    func execute(reset: Bool) async throws -> HomeFeed
}

final class HomeUseCaseImpl: HomeUseCase {
    private let repo: HomeRepository
    
    init(repo: HomeRepository = HomeRepositoryImpl()) {
        self.repo = repo
    }
    
    func execute(reset: Bool) async throws -> HomeFeed {
        try await repo.load(reset: reset).asDomain()
    }
    
}
