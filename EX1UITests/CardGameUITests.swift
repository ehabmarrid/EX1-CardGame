import XCTest
import CoreLocation

@MainActor
final class CardGameUITests: XCTestCase {
    private let app = XCUIApplication()
    private let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    func testLocationDeniedBlocksPlay() {
        app.resetAuthorizationStatus(for: .location)
        defer { app.resetAuthorizationStatus(for: .location) }
        app.launchArguments = ["-playerName", "Gabi"]
        app.launch()
        let deny = springboard.buttons.matching(NSPredicate(format: "label CONTAINS 'Allow' AND label BEGINSWITH 'Don'")).firstMatch
        XCTAssertTrue(deny.waitForExistence(timeout: 8))
        deny.tap()
        XCTAssertTrue(app.buttons["locationButton"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["startButton"].exists)
    }

    func testFullGameAndReturnToMenu() {
        let device = XCUIDevice.shared
        defer { device.location = nil }
        app.resetAuthorizationStatus(for: .location)
        device.location = XCUILocation(location: CLLocation(latitude: 32.0840, longitude: 34.8878))
        app.launch()
        let allow = springboard.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Allow While Using'")).firstMatch
        XCTAssertTrue(allow.waitForExistence(timeout: 8))
        allow.tap()

        let start = app.buttons["startButton"]
        XCTAssertTrue(start.waitForExistence(timeout: 15))
        XCTAssertTrue(app.staticTexts["Card Game"].exists)
        XCTAssertTrue(app.images["eastPin"].exists)
        XCTAssertFalse(app.images["westPin"].exists)
        let insert = app.buttons["nameButton"]
        if insert.exists {
            XCTAssertFalse(start.isEnabled)
            insert.tap()
            let alert = app.alerts.firstMatch
            XCTAssertFalse(alert.buttons["Save"].isEnabled)
            alert.textFields.firstMatch.typeText("Ehab")
            alert.buttons["Save"].tap()
        }
        let greeting = app.staticTexts["greetingLabel"]
        XCTAssertTrue(greeting.waitForExistence(timeout: 5))
        let savedGreeting = greeting.label
        let name = String(savedGreeting.dropFirst(3))
        XCTAssertFalse(name.isEmpty)
        XCTAssertTrue(start.isEnabled)
        start.tap()
        XCTAssertTrue(app.staticTexts["eastName"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["eastName"].label, name)
        XCTAssertEqual(app.staticTexts["westName"].label, "PC")
        XCTAssertEqual(app.buttons.count, 0)
        XCTAssertTrue(app.staticTexts["winnerLabel"].waitForExistence(timeout: 65))
        let winner = app.staticTexts["winnerLabel"].label
        XCTAssertTrue(["Winner: PC", "Winner: \(name)"].contains(winner))
        XCTAssertTrue(app.staticTexts["scoreLabel"].label.hasPrefix("Score: "))
        app.buttons["backButton"].tap()
        XCTAssertTrue(start.waitForExistence(timeout: 10))
        XCTAssertEqual(greeting.label, savedGreeting)

        app.terminate()
        device.location = XCUILocation(location: CLLocation(latitude: 32.0853, longitude: 34.7818))
        app.launch()
        XCTAssertTrue(start.waitForExistence(timeout: 15))
        XCTAssertTrue(app.images["westPin"].exists)
        XCTAssertFalse(app.images["eastPin"].exists)
        XCTAssertEqual(greeting.label, savedGreeting)
        XCTAssertFalse(insert.exists)
        start.tap()
        XCTAssertTrue(app.staticTexts["westName"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["westName"].label, name)
        XCTAssertEqual(app.staticTexts["eastName"].label, "PC")
    }
}
