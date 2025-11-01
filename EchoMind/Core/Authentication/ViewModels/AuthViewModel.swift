//
//  AuthViewModel.swift
//  EchoMind
//
//  Created on 2025
//

import Foundation
import SwiftUI
import Supabase
import Combine

class AuthViewModel: ObservableObject {
    
    @Published var isAuthenticated = false
    @Published var currentUser: Supabase.User?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let database = DatabaseService.shared
    
    // MARK: - Sign Up
    @MainActor
    func signUp(email: String, password: String, fullName: String) async {
        print("🚀 signUp called - email: \(email), fullName: \(fullName)")
        
        guard validateSignUp(email: email, password: password, fullName: fullName) else {
            print("❌ Validation failed, errorMessage: \(errorMessage ?? "none")")
            return
        }
        
        print("✅ Validation passed, calling database.signUp...")
        isLoading = true
        errorMessage = nil
        
        do {
            let user = try await database.signUp(email: email, password: password, fullName: fullName)
            print("✅ User created: \(user.id)")
            currentUser = user
            isAuthenticated = true
            print("✅ isAuthenticated set to true")
        } catch {
            print("❌ SignUp error: \(error)")
            errorMessage = "Kayıt başarısız: \(error.localizedDescription)"
        }
        
        isLoading = false
        print("🏁 signUp completed, isAuthenticated: \(isAuthenticated)")
    }
    
    // MARK: - Sign In
    @MainActor
    func signIn(email: String, password: String) async {
        print("🔐 signIn called - email: \(email)")
        
        guard validateSignIn(email: email, password: password) else {
            print("❌ Validation failed")
            return
        }
        
        print("✅ Validation passed, calling database.signIn...")
        isLoading = true
        errorMessage = nil
        
        do {
            let user = try await database.signIn(email: email, password: password)
            print("✅ User signed in: \(user.id)")
            currentUser = user
            isAuthenticated = true
            print("✅ isAuthenticated set to true")
        } catch {
            print("❌ SignIn error: \(error)")
            errorMessage = "Giriş başarısız: Email veya şifre hatalı"
        }
        
        isLoading = false
        print("🏁 signIn completed, isAuthenticated: \(isAuthenticated)")
    }
    
    // MARK: - Sign Out
    @MainActor
    func signOut() async {
        isLoading = true
        
        do {
            try await database.signOut()
            currentUser = nil
            isAuthenticated = false
        } catch {
            errorMessage = "Çıkış yapılamadı"
        }
        
        isLoading = false
    }
    
    // MARK: - Check Session
    @MainActor
    func checkSession() async {
        do {
            if let user = try await database.getCurrentUser() {
                currentUser = user
                isAuthenticated = true
            }
        } catch {
            isAuthenticated = false
        }
    }
    
    // MARK: - Validation
    private func validateSignUp(email: String, password: String, fullName: String) -> Bool {
        if fullName.isEmpty {
            errorMessage = "İsim boş olamaz"
            return false
        }
        
        if fullName.count < 2 {
            errorMessage = "İsim en az 2 karakter olmalı"
            return false
        }
        
        return validateSignIn(email: email, password: password)
    }
    
    private func validateSignIn(email: String, password: String) -> Bool {
        print("🔍 validateSignIn called - email: \(email), password length: \(password.count)")
        
        if email.isEmpty {
            print("❌ Email is empty")
            errorMessage = "Email boş olamaz"
            return false
        }
        
        if !isValidEmail(email) {
            print("❌ Email validation failed")
            errorMessage = "Geçerli bir email adresi girin"
            return false
        }
        
        if password.isEmpty {
            print("❌ Password is empty")
            errorMessage = "Şifre boş olamaz"
            return false
        }
        
        if password.count < Constants.Limits.minPasswordLength {
            print("❌ Password too short: \(password.count) < \(Constants.Limits.minPasswordLength)")
            errorMessage = "Şifre en az \(Constants.Limits.minPasswordLength) karakter olmalı"
            return false
        }
        
        print("✅ Validation passed!")
        return true
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        // Basit email kontrolü: @ ve . içermeli
        let hasAt = email.contains("@")
        let hasDot = email.contains(".")
        let isLongEnough = email.count > 5
        
        print("📧 Email validation for: \(email)")
        print("   Has @: \(hasAt), Has .: \(hasDot), Length > 5: \(isLongEnough)")
        
        return hasAt && hasDot && isLongEnough
    }
    
    // MARK: - Password Strength
    func passwordStrength(_ password: String) -> PasswordStrength {
        if password.isEmpty {
            return .none
        }
        
        var strength = 0
        
        if password.count >= 8 { strength += 1 }
        if password.count >= 12 { strength += 1 }
        if password.rangeOfCharacter(from: .uppercaseLetters) != nil { strength += 1 }
        if password.rangeOfCharacter(from: .lowercaseLetters) != nil { strength += 1 }
        if password.rangeOfCharacter(from: .decimalDigits) != nil { strength += 1 }
        if password.rangeOfCharacter(from: CharacterSet(charactersIn: "!@#$%^&*()_+-=[]{}|;:,.<>?")) != nil { strength += 1 }
        
        if strength <= 2 { return .weak }
        if strength <= 4 { return .medium }
        return .strong
    }
}

// MARK: - Password Strength Enum
enum PasswordStrength {
    case none
    case weak
    case medium
    case strong
    
    var text: String {
        switch self {
        case .none: return ""
        case .weak: return "Zayıf"
        case .medium: return "Orta"
        case .strong: return "Güçlü"
        }
    }
}
