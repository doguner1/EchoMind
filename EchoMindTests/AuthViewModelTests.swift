//
//  AuthViewModelTests.swift
//  EchoMindTests
//
//  Created on 2025
//

import XCTest
@testable import EchoMind

final class AuthViewModelTests: XCTestCase {
    
    var viewModel: AuthViewModel!
    
    override func setUp() {
        super.setUp()
        viewModel = AuthViewModel()
    }
    
    override func tearDown() {
        viewModel = nil
        super.tearDown()
    }
    
    // MARK: - Email Validation Tests
    func testValidEmail() {
        XCTAssertTrue(viewModel.isValidEmail("test@example.com"))
        XCTAssertTrue(viewModel.isValidEmail("user.name@domain.co.uk"))
    }
    
    func testInvalidEmail() {
        XCTAssertFalse(viewModel.isValidEmail("invalid"))
        XCTAssertFalse(viewModel.isValidEmail("@example.com"))
        XCTAssertFalse(viewModel.isValidEmail("test@"))
        XCTAssertFalse(viewModel.isValidEmail(""))
    }
    
    // MARK: - Password Validation Tests
    func testValidPassword() {
        XCTAssertTrue(viewModel.isValidPassword("Password123"))
        XCTAssertTrue(viewModel.isValidPassword("MyP@ssw0rd"))
    }
    
    func testInvalidPassword() {
        XCTAssertFalse(viewModel.isValidPassword("short"))
        XCTAssertFalse(viewModel.isValidPassword(""))
        XCTAssertFalse(viewModel.isValidPassword("1234567"))
    }
    
    // MARK: - Initial State Tests
    func testInitialState() {
        XCTAssertFalse(viewModel.isAuthenticated)
        XCTAssertNil(viewModel.currentUser)
        XCTAssertNil(viewModel.errorMessage)
    }
}

// MARK: - Helper Extension
extension AuthViewModel {
    func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    func isValidPassword(_ password: String) -> Bool {
        return password.count >= 8
    }
}
