//
//  ThamanyahPodcastUITests.swift
//  ThamanyahPodcastUITests
//
//  Created by Mahmoud Abd ElAziz on 11/09/2025.
//

import XCTest

extension XCTestCase {
    func dismissSystemAlerts(app: XCUIApplication) {
        addUIInterruptionMonitor(withDescription: "System Alerts") { alert in
            if alert.buttons["Don’t Allow"].exists { alert.buttons["Don’t Allow"].tap(); return true }
            if alert.buttons["Don't Allow"].exists { alert.buttons["Don't Allow"].tap(); return true }
            if alert.buttons["Allow"].exists { alert.buttons["Allow"].tap(); return true }
            if alert.buttons["OK"].exists { alert.buttons["OK"].tap(); return true }
            if alert.buttons["موافق"].exists { alert.buttons["موافق"].tap(); return true }
            if alert.buttons["السماح"].exists { alert.buttons["السماح"].tap(); return true }
            return false
        }
        app.tap()
    }
}

final class ThamanyahPodcastUITests: XCTestCase {

    let app = XCUIApplication()

    var tabBar: XCUIElement { app.tabBars.firstMatch }

    func tabButton(_ titles: [String]) -> XCUIElement {
        for t in titles {
            let inTab = tabBar.buttons[t]
            if inTab.exists { return inTab }
            let any = app.buttons[t]
            if any.exists { return any }
        }
        return tabBar.buttons.firstMatch
    }

    var homeTab: XCUIElement { tabButton(["الرئيسية", "Home"]) }
    var searchTab: XCUIElement { tabButton(["بحث", "Search"]) }

    override func setUpWithError() throws {

        continueAfterFailure = false

        app.launch()
        dismissSystemAlerts(app: app)
        _ = tabBar.waitForExistence(timeout: 8)

    }

    override func tearDownWithError() throws {
    }

    @MainActor
    func testExample() throws {
        let app = XCUIApplication()
        app.launch()

    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
