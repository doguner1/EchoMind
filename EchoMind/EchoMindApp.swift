//
//  EchoMindApp.swift
//  EchoMind
//
//  Created by qwerty on 16.10.2025.
//

import SwiftUI

@main
struct EchoMindApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    @State private var isCheckingSession = true
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    
    var body: some Scene {
        WindowGroup {
            Group {
                if isCheckingSession {
                    SplashView()
                } else if !hasSeenOnboarding {
                    OnboardingView()
                } else if authViewModel.isAuthenticated {
                    ContentView()
                        .environmentObject(authViewModel)
                } else {
                    LoginView()
                        .environmentObject(authViewModel)
                }
            }
            .task {
                await authViewModel.checkSession()
                isCheckingSession = false
            }
        }
    }
}

// MARK: - Splash View
struct SplashView: View {
    var body: some View {
        ZStack {
            Color(hex: "1E1E2E")
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 80))
                    .foregroundColor(Color(hex: "7C3AED"))
                
                Text("EchoMind")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
                
                ProgressView()
                    .tint(Color(hex: "7C3AED"))
            }
        }
    }
}
