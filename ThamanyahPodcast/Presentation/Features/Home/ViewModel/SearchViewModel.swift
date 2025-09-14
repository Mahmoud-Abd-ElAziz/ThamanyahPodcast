//
//  SearchViewModel.swift
//  ThamanyahPodcast
//
//  Created by Mahmoud Abd ElAziz on 12/09/2025.
//

import Foundation

@MainActor
public final class SearchViewModel: ObservableObject {

    public enum State: Equatable {
        case idle
        case loading
        case ready
        case error(String)
    }
 
    @Published public private(set) var state: State = .idle
    @Published public var query: String = "" { didSet { scheduleSearch() } }
    @Published public private(set) var resultsSections: [FeedSection] = []
    @Published public private(set) var resultsCount: Int = 0

    private let searchUC: SearchUseCase
    private let debouncer: DebouncerType

    init(searchUC: SearchUseCase = SearchUseCaseImpl(), debouncer: DebouncerType = DefaultDebouncerAdapter()) {
        self.searchUC = searchUC
        self.debouncer = debouncer
    }

    deinit {
        let d = debouncer
        Task.detached {
            await d.cancel()
        }
    }


    public func searchNow() {
        scheduleSearch()
    }

    public func clear() {
        query = ""
        resultsSections = []
        resultsCount = 0
    }

   
}
// MARK: - Private
extension SearchViewModel {
    private func scheduleSearch() {
        Task { @MainActor [query] in
            await debouncer.schedule(milliseconds: 200) { [weak self] in
                guard let self else { return }
                await self.applySearch(for: query)
            }
        }
    }

    private func applySearch(for text: String) async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            resultsSections = []
            resultsCount = 0
            state = .idle
            return
        }

        state = .loading
        do {
            let feed = try await searchUC.execute(query: trimmed)
            resultsSections = feed.sections
            resultsCount = feed.sections.reduce(0) { $0 + $1.items.count }
            state = .ready
        } catch {
            resultsSections = []
            resultsCount = 0
            state = .error(error.localizedDescription)
        }
    }
}
