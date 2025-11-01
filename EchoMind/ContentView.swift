//
//  ContentView.swift
//  EchoMind
//
//  Created by qwerty on 16.10.2025.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Home Tab
            HomeView(selectedTab: $selectedTab)
                .environmentObject(authViewModel)
                .tabItem {
                    Label("Ana Sayfa", systemImage: "house.fill")
                }
                .tag(0)
            
            // Chat Tab
            ChatView()
                .environmentObject(authViewModel)
                .tabItem {
                    Label("Sohbet", systemImage: "message.fill")
                }
                .tag(1)
            
            // Progress Tab
            ProgressScreenView()
                .environmentObject(authViewModel)
                .tabItem {
                    Label("İlerleme", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(2)
            
            // Profile Tab
            ProfileView()
                .environmentObject(authViewModel)
                .tabItem {
                    Label("Profil", systemImage: "person.fill")
                }
                .tag(3)
        }
        .tint(.appAccent)
    }
}

#Preview {
    ContentView()
}
