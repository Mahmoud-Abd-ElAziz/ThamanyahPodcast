//
//  HomeViewModelTests.swift
//  ThamanyahPodcastTests
//
//  Created by Mahmoud Abd ElAziz on 13/09/2025.
//

import Foundation
import XCTest
@testable import ThamanyahPodcast

@MainActor
final class HomeViewModelTests: XCTestCase {
    
    func test_loadInitial_success_setsStateAndData() async {
        let feed = makeFeed()
        let mockUC = MockHomeUseCase(results: [.success(feed)])
        let vm = HomeViewModel(homeUC: mockUC)

        await vm.loadInitial()

        XCTAssertEqual(vm.state, .loaded)
        XCTAssertEqual(vm.sections.count, feed.sections.count)
        XCTAssertEqual(vm.pagination?.totalPages, 10)
        XCTAssertEqual(mockUC.calls, [true])
    }

    func test_loadInitial_failure_setsError() async {
        let mockUC = MockHomeUseCase(results: [.failure(TestError.forced)])
        let vm = HomeViewModel(homeUC: mockUC)

        await vm.loadInitial()

        if case .error(let msg) = vm.state {
            XCTAssertFalse(msg.isEmpty)
        } else {
            XCTFail("Expected error state")
        }
    }

    func test_loadNextPage_callsUseCaseWithResetFalse() async {
        let feed1 = makeFeed()
        let feed2 = makeFeed(topCount: 3, episodeCount: 3)
        let mockUC = MockHomeUseCase(results: [.success(feed1), .success(feed2)])
        let vm = HomeViewModel(homeUC: mockUC)

        await vm.loadInitial()
        await vm.loadNextPage()

        XCTAssertEqual(mockUC.calls, [true, false])
        XCTAssertEqual(vm.sections.count, feed2.sections.count)
    }

    func test_refresh_callsUseCaseWithResetTrue() async {
        let feed1 = makeFeed()
        let feed2 = makeFeed(topCount: 1, episodeCount: 1)
        let mockUC = MockHomeUseCase(results: [.success(feed1), .success(feed2)])
        let vm = HomeViewModel(homeUC: mockUC)

        await vm.loadInitial()
        await vm.refresh()

        XCTAssertEqual(mockUC.calls, [true, true])
        XCTAssertEqual(vm.state, .loaded)
        XCTAssertEqual(vm.sections.count, feed2.sections.count)
    }
}
