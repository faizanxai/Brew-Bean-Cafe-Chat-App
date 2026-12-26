import XCTest

final class BrewBeanChatAppUITests: XCTestCase {

    func testSendMessageAppearsInChat() {
        let app = XCUIApplication()
        app.launchArguments.append("-uiTesting")
        app.launch()

        let composer = app.descendants(matching: .any)
            .matching(identifier: "messageComposer")
            .firstMatch

        XCTAssertTrue(composer.waitForExistence(timeout: 10), "Composer not found")
        composer.tap()
        composer.typeText("Hello Brew & Bean")

        let sendButton = app.buttons["sendButton"]
        XCTAssertTrue(sendButton.waitForExistence(timeout: 5), "Send button not found")
        sendButton.tap()

        let sentMessage = app.staticTexts["Hello Brew & Bean"]
        XCTAssertTrue(sentMessage.waitForExistence(timeout: 10), "Sent message did not appear")
    }
}
