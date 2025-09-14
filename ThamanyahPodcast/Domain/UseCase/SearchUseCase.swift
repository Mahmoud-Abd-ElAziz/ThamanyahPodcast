//
//  SearchUseCase.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 12/09/2025.
//

import Foundation

protocol SearchUseCase {
    func execute(query: String) async throws -> HomeFeed
}

final class SearchUseCaseImpl: SearchUseCase {
    private let repo: SearchRepository
    
    init(repo: SearchRepository = SearchRepositoryImpl()) {
        self.repo = repo
    }
    
    func execute(query: String) async throws -> HomeFeed {
        try await repo.search(query).asDomain()
    }
    
}
