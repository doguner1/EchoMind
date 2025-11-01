//
//  OnboardingView.swift
//  EchoMind
//
//  Created on 2025
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @State private var currentPage = 0
    @Environment(\.colorScheme) var colorScheme
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "clock.fill",
            title: "7/24 Seninle",
            description: "İstediğin zaman, istediğin yerde. Her an yanındayız."
        ),
        OnboardingPage(
            icon: "heart.text.square.fill",
            title: "Duygularını Takip Et",
            description: "Günlük ruh haline göre kişiselleştirilmiş destek."
        ),
        OnboardingPage(
            icon: "chart.line.uptrend.xyaxis",
            title: "İlerlemeni Gör",
            description: "Duygusal yolculuğunu grafiklerle takip et."
        )
    ]
    
    var body: some View {
        ZStack {
            Color.appBackground(for: colorScheme)
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                // Skip Button
                HStack {
                    Spacer()
                    if currentPage < pages.count - 1 {
                        Button("Geç") {
                            hasSeenOnboarding = true
                        }
                        .foregroundColor(Color.secondaryText(for: colorScheme))
                        .padding()
                    }
                }
                
                Spacer()
                
                // Page Content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index], colorScheme: colorScheme)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .indexViewStyle(.page(backgroundDisplayMode: .always))
                
                Spacer()
                
                // Bottom Button
                Button {
                    if currentPage < pages.count - 1 {
                        withAnimation {
                            currentPage += 1
                        }
                    } else {
                        hasSeenOnboarding = true
                    }
                } label: {
                    Text(currentPage == pages.count - 1 ? "Başla" : "Devam")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.Gradients.primaryGradient)
                        .cornerRadius(16)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            }
        }
    }
}

// MARK: - Onboarding Page Model
struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
}

// MARK: - Onboarding Page View
struct OnboardingPageView: View {
    let page: OnboardingPage
    let colorScheme: ColorScheme
    
    var body: some View {
        VStack(spacing: 32) {
            Circle()
                .fill(Color.Gradients.primaryGradient)
                .frame(width: 120, height: 120)
                .overlay(
                    Image(systemName: page.icon)
                        .font(.system(size: 50))
                        .foregroundColor(.white)
                )
                .shadow(color: Color.appAccent.opacity(0.3), radius: 20, x: 0, y: 10)
            
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(Color.primaryText(for: colorScheme))
                    .multilineTextAlignment(.center)
                
                Text(page.description)
                    .font(.body)
                    .foregroundColor(Color.secondaryText(for: colorScheme))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
        }
    }
}

#Preview {
    OnboardingView()
}
