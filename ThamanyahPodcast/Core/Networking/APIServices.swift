//
//  APIServices.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 12/09/2025.
//

import Foundation

protocol APIServiceProtocol:APIClient {
    func getHomeSections(page: Int?) async throws -> HomeResponseDTO
    func search(query: String) async throws -> HomeResponseDTO
}

final class APIServiceImpl: APIServiceProtocol {
    func getHomeSections(page: Int?) async throws -> HomeResponseDTO {
        try await get(for: AppAPIRouter.home(page: page), with: HomeResponseDTO.self)
    }
    
    func search(query: String) async throws -> HomeResponseDTO {
        try await get(for: AppAPIRouter.search(query: query), with: HomeResponseDTO.self)
    }
}
