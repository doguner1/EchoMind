//
//  ChatFlowTests.swift
//  EchoMindUITests
//
//  Created on 2025
//

import XCTest

final class ChatFlowTests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["UI-Testing"]
        app.launch()
        
        // Assume user is logged in for these tests
        // You may need to implement a test login flow
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    // MARK: - Chat Screen Tests
    func testChatScreenElements() throws {
        // Navigate to chat tab
        let chatTab = app.tabBars.buttons["Sohbet"]
        XCTAssertTrue(chatTab.waitForExistence(timeout: 5))
        chatTab.tap()
        
        // Check UI elements
        XCTAssertTrue(app.textFields["Mesajınızı yazın..."].exists)
        XCTAssertTrue(app.buttons.matching(identifier: "mic.fill").element.exists)
        XCTAssertTrue(app.buttons.matching(identifier: "paperplane").element.exists)
    }
    
    func testSendMessage() throws {
        // Navigate to chat
        app.tabBars.buttons["Sohbet"].tap()
        
        // Type message
        let textField = app.textFields["Mesajınızı yazın..."]
        textField.tap()
        textField.typeText("Merhaba")
        
        // Send message
        let sendButton = app.buttons.matching(identifier: "paperplane.fill").element
        XCTAssertTrue(sendButton.waitForExistence(timeout: 2))
        sendButton.tap()
        
        // Message should appear
        XCTAssertTrue(app.staticTexts["Merhaba"].waitForExistence(timeout: 3))
    }
    
    func testVoiceRecordButton() throws {
        // Navigate to chat
        app.tabBars.buttons["Sohbet"].tap()
        
        // Tap voice button
        let voiceButton = app.buttons.matching(identifier: "mic.fill").element
        XCTAssertTrue(voiceButton.exists)
        voiceButton.tap()
        
        // Should show recording state or permission alert
        // This depends on permission state
    }
}
