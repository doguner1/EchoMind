//
//  LoginView.swift
//  EchoMind
//
//  Created on 2025
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @Environment(\.colorScheme) var colorScheme
    
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var shakeCount = 0
    @State private var isAppearing = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color.appBackground(for: colorScheme)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 30) {
                        Spacer(minLength: 60)
                        
                        // Logo & Title
                        logoSection
                        
                        // Input Fields
                        inputSection
                        
                        // Error Message
                        if let error = viewModel.errorMessage {
                            errorSection(error)
                        }
                        
                        // Login Button
                        loginButton
                        
                        // Register Link
                        registerLink
                        
                        Spacer()
                    }
                    .padding(.horizontal, 24)
                }
            }
            .navigationBarHidden(true)
        }
    }
    
    // MARK: - Logo Section
    private var logoSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "brain.head.profile")
                .font(.system(size: 60))
                .foregroundColor(.appAccent)
                .scaleEffect(isAppearing ? 1.0 : 0.5)
                .opacity(isAppearing ? 1.0 : 0.0)
            
            Text("EchoMind")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(Color.primaryText(for: colorScheme))
                .opacity(isAppearing ? 1.0 : 0.0)
                .offset(y: isAppearing ? 0 : 20)
            
            Text("7/24 Duygusal Destek")
                .font(.subheadline)
                .foregroundColor(Color.secondaryText(for: colorScheme))
                .opacity(isAppearing ? 1.0 : 0.0)
                .offset(y: isAppearing ? 0 : 20)
        }
        .padding(.bottom, 20)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                isAppearing = true
            }
        }
    }
    
    // MARK: - Input Section
    private var inputSection: some View {
        VStack(spacing: 16) {
            // Email Field
            CustomTextField(
                placeholder: "Email",
                text: $email,
                icon: "envelope",
                keyboardType: .emailAddress
            )
            .shake(trigger: shakeCount)
            .opacity(isAppearing ? 1.0 : 0.0)
            .offset(x: isAppearing ? 0 : -20)
            .animation(.spring(response: 0.6).delay(0.1), value: isAppearing)
            
            // Password Field
            CustomSecureField(
                placeholder: "Şifre",
                text: $password,
                icon: "lock",
                showPassword: $showPassword
            )
            .shake(trigger: shakeCount)
            .opacity(isAppearing ? 1.0 : 0.0)
            .offset(x: isAppearing ? 0 : -20)
            .animation(.spring(response: 0.6).delay(0.2), value: isAppearing)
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
    
    // MARK: - Login Button
    private var loginButton: some View {
        Button {
            Task {
                await viewModel.signIn(email: email, password: password)
                if viewModel.errorMessage != nil {
                    withAnimation {
                        shakeCount += 1
                    }
                }
            }
        } label: {
            HStack {
                if viewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("Giriş Yap")
                        .font(.headline)
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(Color.Gradients.primaryGradient)
            .cornerRadius(Constants.UI.buttonCornerRadius)
        }
        .disabled(viewModel.isLoading)
    }
    
    // MARK: - Register Link
    private var registerLink: some View {
        NavigationLink {
            RegisterView()
        } label: {
            HStack(spacing: 4) {
                Text("Hesabın yok mu?")
                    .foregroundColor(Color.secondaryText(for: colorScheme))
                Text("Kayıt Ol")
                    .foregroundColor(.appAccent)
                    .fontWeight(.semibold)
            }
            .font(.subheadline)
        }
    }
}

// MARK: - Custom TextField
struct CustomTextField: View {
    let placeholder: String
    @Binding var text: String
    let icon: String
    var keyboardType: UIKeyboardType = .default
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(Color.secondaryText(for: colorScheme))
                .frame(width: 20)
            
            TextField(placeholder, text: $text)
                .keyboardType(keyboardType)
                .autocapitalization(.none)
                .foregroundColor(Color.primaryText(for: colorScheme))
        }
        .padding()
        .background(Color.cardBackground(for: colorScheme))
        .cornerRadius(12)
    }
}

// MARK: - Custom Secure Field
struct CustomSecureField: View {
    let placeholder: String
    @Binding var text: String
    let icon: String
    @Binding var showPassword: Bool
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(Color.secondaryText(for: colorScheme))
                .frame(width: 20)
            
            if showPassword {
                TextField(placeholder, text: $text)
                    .autocapitalization(.none)
            } else {
                SecureField(placeholder, text: $text)
            }
            
            Button {
                showPassword.toggle()
            } label: {
                Image(systemName: showPassword ? "eye.slash" : "eye")
                    .foregroundColor(Color.secondaryText(for: colorScheme))
            }
        }
        .padding()
        .background(Color.cardBackground(for: colorScheme))
        .cornerRadius(12)
    }
}

#Preview {
    LoginView()
}
