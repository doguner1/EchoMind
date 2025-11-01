//
//  ProfileView.swift
//  EchoMind
//
//  Created on 2025
//

import SwiftUI
import Supabase

struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.colorScheme) var colorScheme
    @State private var showLogoutAlert = false
    @State private var showPremium = false
    @State private var showSettings = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground(for: colorScheme)
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Profile Header
                        profileHeader
                        
                        // Account Section
                        accountSection
                        
                        // Settings Section
                        settingsSection
                        
                        // About Section
                        aboutSection
                        
                        // Logout Button
                        logoutButton
                        
                        Spacer(minLength: 20)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                }
            }
            .navigationTitle("Profil")
            .navigationBarTitleDisplayMode(.large)
            .alert("Çıkış Yap", isPresented: $showLogoutAlert) {
                Button("İptal", role: .cancel) { }
                Button("Çıkış Yap", role: .destructive) {
                    Task {
                        await authViewModel.signOut()
                    }
                }
            } message: {
                Text("Çıkış yapmak istediğinize emin misiniz?")
            }
            .sheet(isPresented: $showPremium) {
                PremiumView()
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
        }
    }
    
    // MARK: - Profile Header
    private var profileHeader: some View {
        VStack(spacing: 16) {
            // Avatar
            Circle()
                .fill(Color.Gradients.primaryGradient)
                .frame(width: 100, height: 100)
                .overlay(
                    Text(getInitials())
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.white)
                )
                .shadow(color: Color.appAccent.opacity(0.3), radius: 15, x: 0, y: 8)
            
            // Name & Email
            VStack(spacing: 4) {
                Text(authViewModel.currentUser?.email?.components(separatedBy: "@").first?.capitalized ?? "Kullanıcı")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color.primaryText(for: colorScheme))
                
                Text(authViewModel.currentUser?.email ?? "")
                    .font(.subheadline)
                    .foregroundColor(Color.secondaryText(for: colorScheme))
            }
        }
        .padding(.vertical, 20)
    }
    
    // MARK: - Account Section
    private var accountSection: some View {
        VStack(spacing: 0) {
            SectionHeader(title: "Hesap")
            
            VStack(spacing: 0) {
                Button {
                    showPremium = true
                } label: {
                    ProfileRow(
                        icon: "crown.fill",
                        title: "Abonelik",
                        subtitle: "Ücretsiz Plan",
                        color: .orange
                    )
                }
                
                Divider()
                    .padding(.leading, 60)
                
                ProfileRow(
                    icon: "envelope.fill",
                    title: "Email",
                    subtitle: authViewModel.currentUser?.email ?? "",
                    color: .blue
                )
            }
            .background(Color.cardBackground(for: colorScheme))
            .cornerRadius(16)
        }
    }
    
    // MARK: - Settings Section
    private var settingsSection: some View {
        VStack(spacing: 0) {
            SectionHeader(title: "Ayarlar")
            
            VStack(spacing: 0) {
                Button {
                    showSettings = true
                } label: {
                    ProfileRow(
                        icon: "gear.circle.fill",
                        title: "Ayarlar",
                        subtitle: "Uygulama ayarları",
                        color: .purple
                    )
                }
                
                Divider()
                    .padding(.leading, 60)
                
                ProfileRow(
                    icon: "moon.fill",
                    title: "Karanlık Mod",
                    subtitle: colorScheme == .dark ? "Açık" : "Kapalı",
                    color: .indigo
                )
                
                Divider()
                    .padding(.leading, 60)
                
                ProfileRow(
                    icon: "lock.fill",
                    title: "Gizlilik",
                    subtitle: "Ayarları Yönet",
                    color: .green
                )
            }
            .background(Color.cardBackground(for: colorScheme))
            .cornerRadius(16)
        }
    }
    
    // MARK: - About Section
    private var aboutSection: some View {
        VStack(spacing: 0) {
            SectionHeader(title: "Hakkında")
            
            VStack(spacing: 0) {
                ProfileRow(
                    icon: "info.circle.fill",
                    title: "Uygulama Hakkında",
                    subtitle: "Versiyon 1.0.0",
                    color: .cyan
                )
                
                Divider()
                    .padding(.leading, 60)
                
                ProfileRow(
                    icon: "doc.text.fill",
                    title: "Kullanım Koşulları",
                    subtitle: "",
                    color: .gray
                )
                
                Divider()
                    .padding(.leading, 60)
                
                ProfileRow(
                    icon: "hand.raised.fill",
                    title: "Gizlilik Politikası",
                    subtitle: "",
                    color: .gray
                )
            }
            .background(Color.cardBackground(for: colorScheme))
            .cornerRadius(16)
        }
    }
    
    // MARK: - Logout Button
    private var logoutButton: some View {
        Button {
            showLogoutAlert = true
        } label: {
            HStack {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.headline)
                
                Text("Çıkış Yap")
                    .font(.headline)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                LinearGradient(
                    colors: [Color.red, Color.red.opacity(0.8)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(16)
        }
    }
    
    // MARK: - Helper
    private func getInitials() -> String {
        guard let email = authViewModel.currentUser?.email else { return "?" }
        let name = email.components(separatedBy: "@").first ?? ""
        return String(name.prefix(2)).uppercased()
    }
}

// MARK: - Section Header
struct SectionHeader: View {
    let title: String
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        Text(title)
            .font(.headline)
            .foregroundColor(Color.secondaryText(for: colorScheme))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 8)
    }
}

// MARK: - Profile Row
struct ProfileRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(color.opacity(0.1))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: icon)
                        .foregroundColor(color)
                        .font(.system(size: 18))
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(Color.primaryText(for: colorScheme))
                
                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(Color.secondaryText(for: colorScheme))
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(Color.secondaryText(for: colorScheme))
        }
        .padding()
        .contentShape(Rectangle())
    }
}

#Preview {
    ProfileView()
        .environmentObject(AuthViewModel())
}
