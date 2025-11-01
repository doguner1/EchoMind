//
//  LoginFlowTests.swift
//  EchoMindUITests
//
//  Created on 2025
//

import XCTest

final class LoginFlowTests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    // MARK: - Onboarding Tests
    func testOnboardingFlow() throws {
        // Skip onboarding if already seen
        if app.buttons["Başla"].exists {
            // First page
            XCTAssertTrue(app.staticTexts["7/24 Seninle"].exists)
            app.buttons["Devam"].tap()
            
            // Second page
            XCTAssertTrue(app.staticTexts["Duygularını Takip Et"].exists)
            app.buttons["Devam"].tap()
            
            // Third page
            XCTAssertTrue(app.staticTexts["İlerlemeni Gör"].exists)
            app.buttons["Başla"].tap()
        }
    }
    
    // MARK: - Login Screen Tests
    func testLoginScreenElements() throws {
        // Wait for login screen
        let loginTitle = app.staticTexts["EchoMind"]
        XCTAssertTrue(loginTitle.waitForExistence(timeout: 5))
        
        // Check UI elements exist
        XCTAssertTrue(app.textFields["Email"].exists)
        XCTAssertTrue(app.secureTextFields["Şifre"].exists)
        XCTAssertTrue(app.buttons["Giriş Yap"].exists)
        XCTAssertTrue(app.buttons["Hesabın yok mu? Kayıt Ol"].exists)
    }
    
    func testLoginWithEmptyFields() throws {
        let loginButton = app.buttons["Giriş Yap"]
        loginButton.tap()
        
        // Should show error or stay on login screen
        XCTAssertTrue(app.staticTexts["EchoMind"].exists)
    }
    
    func testNavigateToRegister() throws {
        let registerButton = app.buttons["Hesabın yok mu? Kayıt Ol"]
        registerButton.tap()
        
        // Should navigate to register screen
        let registerTitle = app.staticTexts["Hesap Oluştur"]
        XCTAssertTrue(registerTitle.waitForExistence(timeout: 2))
    }
    
    // MARK: - Performance Tests
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
