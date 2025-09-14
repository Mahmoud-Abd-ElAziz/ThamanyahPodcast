//
//  HomeRepository.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 12/09/2025.
//

import Foundation

protocol HomeRepository {
    func load(reset: Bool) async throws -> HomeResponseDTO
}

actor HomeRepositoryImpl: HomeRepository {
    private let apiServices: APIServiceProtocol
    private let cache: DiskCacheProtocol
    private var paging = Paging()

    init(api: APIServiceProtocol = APIServiceImpl(), cache: DiskCacheProtocol = DiskCacheImpl()) {
        self.apiServices = api
        self.cache = cache
    }

    func load(reset: Bool) async throws -> HomeResponseDTO {
        if reset { paging.reset() }
        guard paging.canLoadMore else {
            return .init(sections: [], pagination: nil)
        }

        let currentPage = paging.page
        let key = cacheKey(for: currentPage)

        do {
            let resp = try await apiServices.getHomeSections(page: currentPage)
            paging.totalPages = resp.pagination?.totalPages
            let sections = resp

            if let data = try? JSONEncoder().encode(sections) {
                cache.store(data, for: key)
            }

            paging.page += 1
            return sections
        } catch {
            if let data = cache.cachedData(for: key),
               let cached = try? JSONDecoder().decode(HomeResponseDTO.self, from: data) {
                paging.page += 1
                return cached
            }
            throw error
        }
    }

    private func cacheKey(for page: Int) -> String {
        "home_sections_page_\(page)"
    }
    
}

private struct Paging {
    var page: Int = 1
    var totalPages: Int? = nil

    mutating func reset() {
        page = 1
        totalPages = nil
    }

    var canLoadMore: Bool {
        guard let totalPages else {
            return true
        }
        return page <= totalPages
    }
}
