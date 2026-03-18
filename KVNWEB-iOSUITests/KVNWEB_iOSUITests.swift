import XCTest

final class KVNWEB_iOSUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments.append("-uitest-reset-state")
        app.launch()
    }

    func testLaunchShowsHomeScreen() {
        XCTAssertTrue(app.otherElements["root.tabView"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.otherElements["screen.home"].waitForExistence(timeout: 5))
    }

    func testCoreTabFlowAndChatOpen() {
        app.tabBars.buttons["Chat"].tap()
        XCTAssertTrue(app.otherElements["screen.chat"].waitForExistence(timeout: 5))

        let firstConversation = app.cells.firstMatch
        XCTAssertTrue(firstConversation.waitForExistence(timeout: 5))
        firstConversation.tap()
        XCTAssertTrue(app.textFields["chat.input"].waitForExistence(timeout: 5))

        app.tabBars.buttons["Workbench"].tap()
        XCTAssertTrue(app.otherElements["screen.workbench"].waitForExistence(timeout: 5))

        app.tabBars.buttons["Settings"].tap()
        XCTAssertTrue(app.otherElements["screen.settings"].waitForExistence(timeout: 5))
    }
}
