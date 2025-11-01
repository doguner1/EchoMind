//
//  RegisterView.swift
//  EchoMind
//
//  Created on 2025
//

import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    
    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var agreedToTerms = false
    @State private var shakeCount = 0
    
    var body: some View {
        ZStack {
            // Background
            Color.appBackground(for: colorScheme)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    Spacer(minLength: 40)
                    
                    // Title
                    titleSection
                    
                    // Input Fields
                    inputSection
                    
                    // Password Strength
                    passwordStrengthIndicator
                    
                    // Terms Checkbox
                    termsSection
                    
                    // Error Message
                    if let error = viewModel.errorMessage {
                        errorSection(error)
                    }
                    
                    // Register Button
                    registerButton
                    
                    Spacer()
                }
                .padding(.horizontal, 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Title Section
    private var titleSection: some View {
        VStack(spacing: 8) {
            Text("Hesap Oluştur")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Color.primaryText(for: colorScheme))
            
            Text("Duygusal yolculuğuna başla")
                .font(.subheadline)
                .foregroundColor(Color.secondaryText(for: colorScheme))
        }
        .padding(.bottom, 20)
    }
    
    // MARK: - Input Section
    private var inputSection: some View {
        VStack(spacing: 16) {
            // Full Name
            CustomTextField(
                placeholder: "Ad Soyad",
                text: $fullName,
                icon: "person"
            )
            .shake(trigger: shakeCount)
            
            // Email
            CustomTextField(
                placeholder: "Email",
                text: $email,
                icon: "envelope",
                keyboardType: .emailAddress
            )
            .shake(trigger: shakeCount)
            
            // Password
            CustomSecureField(
                placeholder: "Şifre (min 8 karakter)",
                text: $password,
                icon: "lock",
                showPassword: $showPassword
            )
            .shake(trigger: shakeCount)
        }
    }
    
    // MARK: - Password Strength Indicator
    private var passwordStrengthIndicator: some View {
        let strength = viewModel.passwordStrength(password)
        
        return VStack(alignment: .leading, spacing: 8) {
            if !password.isEmpty {
                HStack {
                    Text("Şifre Gücü:")
                        .font(.caption)
                        .foregroundColor(Color.secondaryText(for: colorScheme))
                    
                    Text(strength.text)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(strength.color(for: colorScheme))
                }
                
                // Strength Bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Color.cardBackground(for: colorScheme))
                            .frame(height: 4)
                        
                        Rectangle()
                            .fill(strength.color(for: colorScheme))
                            .frame(width: geometry.size.width * strengthProgress(strength), height: 4)
                    }
                }
                .frame(height: 4)
                .cornerRadius(2)
            }
        }
        .frame(height: password.isEmpty ? 0 : 40)
        .animation(.easeInOut(duration: 0.2), value: password)
    }
    
    private func strengthProgress(_ strength: PasswordStrength) -> CGFloat {
        switch strength {
        case .none: return 0
        case .weak: return 0.33
        case .medium: return 0.66
        case .strong: return 1.0
        }
    }
    
    // MARK: - Terms Section
    private var termsSection: some View {
        Button {
            agreedToTerms.toggle()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: agreedToTerms ? "checkmark.square.fill" : "square")
                    .foregroundColor(agreedToTerms ? .appAccent : Color.secondaryText(for: colorScheme))
                    .font(.title3)
                
                Text("Gizlilik Politikası ve Kullanım Koşullarını kabul ediyorum")
                    .font(.caption)
                    .foregroundColor(Color.secondaryText(for: colorScheme))
                    .multilineTextAlignment(.leading)
                
                Spacer()
            }
        }
    }
    
    // MARK: - Error Section
    private func errorSection(_ message: String) -> some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
            Text(message)
                .font(.caption)
        }
        .foregroundColor(.errorColor(for: colorScheme))
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.errorColor(for: colorScheme).opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - Register Button
    private var registerButton: some View {
        Button {
            guard agreedToTerms else {
                viewModel.errorMessage = "Lütfen kullanım koşullarını kabul edin"
                withAnimation {
                    shakeCount += 1
                }
                return
            }
            
            Task {
                await viewModel.signUp(email: email, password: password, fullName: fullName)
                if viewModel.errorMessage != nil {
                    withAnimation {
                        shakeCount += 1
                    }
                } else if viewModel.isAuthenticated {
                    dismiss()
                }
            }
        } label: {
            HStack {
                if viewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("Kayıt Ol")
                        .font(.headline)
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                agreedToTerms
                    ? Color.Gradients.primaryGradient
                    : LinearGradient(colors: [Color.gray], startPoint: .leading, endPoint: .trailing)
            )
            .cornerRadius(Constants.UI.buttonCornerRadius)
        }
        .disabled(viewModel.isLoading || !agreedToTerms)
    }
}

// MARK: - Password Strength Color Extension
extension PasswordStrength {
    func color(for colorScheme: ColorScheme) -> Color {
        switch self {
        case .none: return .clear
        case .weak: return Color.errorColor(for: colorScheme)
        case .medium: return Color.warningColor(for: colorScheme)
        case .strong: return Color.successColor(for: colorScheme)
        }
    }
}

#Preview {
    NavigationStack {
        RegisterView()
    }
}
