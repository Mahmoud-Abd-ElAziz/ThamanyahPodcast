//
//  HomeViewModel.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 12/09/2025.
//

import Foundation

@MainActor
public final class HomeViewModel: ObservableObject {
    
    public enum State: Equatable {
        case idle, loading, loaded
        case error(String)
    }

    @Published public private(set) var state: State = .idle
    @Published public private(set) var sections: [FeedSection] = []
    @Published public private(set) var pagination: Pagination? = nil

    private let homeUseCase: HomeUseCase

    init(homeUC: HomeUseCase = HomeUseCaseImpl()) {
        self.homeUseCase = homeUC
    }

    
    
   
}
// MARK: - Public API
extension HomeViewModel {
    
    public func loadInitial() async {
        await load(reset: true)
    }
    /// If reset == true → fetch from page 1; if false → fetch next page (the use case manages cursor)
    public func load(reset: Bool) async {
        state = .loading
        do {
            let feed = try await homeUseCase.execute(reset: reset)
            sections = feed.sections
            pagination = feed.pagination
            state = .loaded
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    public func refresh() async {
        await load(reset: true)
    }
    public func loadNextPage() async {
        await load(reset: false)
    }
    
    
}
