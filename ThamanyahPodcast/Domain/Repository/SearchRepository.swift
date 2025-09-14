//
//  SearchRepository.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 12/09/2025.
//

import Foundation
import CryptoKit

protocol SearchRepository {
    func search(_ q: String) async throws -> HomeResponseDTO
}

actor SearchRepositoryImpl: SearchRepository {
    private let api: APIServiceProtocol
    private let cache: DiskCacheProtocol

    init(api: APIServiceProtocol = APIServiceImpl(), cache: DiskCacheProtocol = DiskCacheImpl()) {
        self.api = api
        self.cache = cache
    }

    func search(_ q: String) async throws -> HomeResponseDTO {
        let normalized = normalize(q)
        guard !normalized.isEmpty else { return .init(sections: [], pagination: nil) }

        let key = cacheKey(for: normalized)

        do {
            let resp = try await api.search(query: q)
            if let data = try? JSONEncoder().encode(resp) {
                cache.store(data, for: key)
            }
            return resp
        } catch {
            if let data = cache.cachedData(for: key),
               let cached = try? JSONDecoder().decode(HomeResponseDTO.self, from: data) {
                return cached
            }
            throw error
        }
    }

    // MARK: - Helpers
    private func normalize(_ q: String) -> String {
        q.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private func cacheKey(for normalized: String) -> String {
        "search_" + sha256(normalized)
    }

    private func sha256(_ s: String) -> String {
        let digest = SHA256.hash(data: Data(s.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }
    
}
