//
//  SearchViewModelTests.swift
//  ThamanyahPodcastTests
//
//  Created by Mahmoud Abd ElAziz on 13/09/2025.
//

import XCTest
@testable import ThamanyahPodcast

@MainActor
final class SearchViewModelTests: XCTestCase {
    
    func test_debounce_executesOnlyLastQuery_once() async {
        let feed = makeFeed()
        let mock = MockSearchUseCase(results: [.success(feed)])
        let vm = SearchViewModel(searchUC: mock)

        vm.query = "s"
        vm.query = "sw"
        vm.query = "swift"

        await waitMilliseconds(260)

        XCTAssertEqual(mock.calls, ["swift"])
        XCTAssertEqual(vm.state, .ready)
        XCTAssertEqual(vm.resultsCount, feed.sections.reduce(0) { $0 + $1.items.count })
    }

    func test_emptyQuery_clearsAndDoesNotCallUseCase() async {
        let mock = MockSearchUseCase(results: [])
        let vm = SearchViewModel(searchUC: mock)

        vm.query = ""
        await waitMilliseconds(220)

        XCTAssertTrue(mock.calls.isEmpty)
        XCTAssertEqual(vm.state, .idle)
        XCTAssertEqual(vm.resultsCount, 0)
        XCTAssertTrue(vm.resultsSections.isEmpty)
    }

    func test_error_setsErrorAndClears() async {
        let mock = MockSearchUseCase(results: [.failure(TestError.forced)])
        let vm = SearchViewModel(searchUC: mock)

        vm.query = "swift"
        await waitMilliseconds(240)

        if case .error = vm.state { } else { XCTFail("Expected error state") }
        XCTAssertTrue(vm.resultsSections.isEmpty)
        XCTAssertEqual(vm.resultsCount, 0)
    }

    func test_stateTransitions_loadingThenReady() async {
        let feed = makeFeed()
        let mock = MockSearchUseCase(results: [.success(feed)], delayMs: 120)
        let vm = SearchViewModel(searchUC: mock)

        vm.query = "swift"

        // After ~200ms debounce, applySearch will set .loading and then await 120ms
        await assertEventually(500) { vm.state == .loading }
        await assertEventually(800) { vm.state == .ready }
    }

    func test_searchNow_usesCurrentQuery() async {
        let feed = makeFeed()
        let mock = MockSearchUseCase(results: [.success(feed)])
        let vm = SearchViewModel(searchUC: mock)

        vm.query = "swift"
        vm.searchNow()
        await waitMilliseconds(240)

        XCTAssertEqual(mock.calls, ["swift"])
        XCTAssertEqual(vm.state, .ready)
    }

//    func test_clear_resetsStateAndResults() async {
//        let feed = makeFeed()
//        let mock = MockSearchUseCase(results: [.success(feed)])
//        let vm = SearchViewModel(searchUC: mock)
//
//        vm.query = "swift"
//        await waitMilliseconds(240)
//        XCTAssertEqual(vm.state, .ready)
//
//        vm.clear()
//        XCTAssertEqual(vm.state, .idle)
//        XCTAssertEqual(vm.resultsCount, 0)
//        XCTAssertTrue(vm.resultsSections.isEmpty)
//    }
    
    func test_clear_resetsStateAndResults() async {
        let uc = MockSearchUseCase()
        let vm = SearchViewModel(searchUC: uc, debouncer: ImmediateDebouncer())

        vm.clear()

        XCTAssertEqual(vm.state, .idle)
        XCTAssertEqual(vm.resultsCount, 0)
        XCTAssertTrue(vm.resultsSections.isEmpty)
    }

    func test_typingEmptyAfterResults_returnsToIdleAndClears() async {
        let feed = makeFeed()
        let mock = MockSearchUseCase(results: [.success(feed)])
        let vm = SearchViewModel(searchUC: mock)

        vm.query = "swift"
        await waitMilliseconds(240)
        XCTAssertEqual(vm.state, .ready)

        vm.query = "  "
        await waitMilliseconds(240)

        XCTAssertEqual(vm.state, .idle)
        XCTAssertEqual(vm.resultsCount, 0)
        XCTAssertTrue(vm.resultsSections.isEmpty)
    }
}

