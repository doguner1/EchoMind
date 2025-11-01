//
//  HomeView.swift
//  EchoMind
//
//  Created on 2025
//

import SwiftUI
import Supabase

struct HomeView: View {
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var viewModel = HomeViewModel()
    @Binding var selectedTab: Int
    @State private var isAppearing = false
    @State private var selectedMood: (emoji: String, name: String)? = nil
    @State private var moodNote: String = ""
    @State private var showMoodSavedAlert = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground(for: colorScheme)
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Header
                        headerSection
                            .padding(.top, 8)
                            .opacity(isAppearing ? 1.0 : 0.0)
                            .offset(y: isAppearing ? 0 : -20)
                        
                        // Mood Widget
                        moodWidget
                            .opacity(isAppearing ? 1.0 : 0.0)
                            .offset(y: isAppearing ? 0 : 20)
                        
                        // Quick Stats Dashboard
                        quickStatsSection
                            .opacity(isAppearing ? 1.0 : 0.0)
                            .offset(y: isAppearing ? 0 : 20)
                        
                        // Quick Chat Button
                        quickChatButton
                            .opacity(isAppearing ? 1.0 : 0.0)
                            .scaleEffect(isAppearing ? 1.0 : 0.9)
                        
                        // Daily Goal Progress
                        dailyGoalSection
                            .opacity(isAppearing ? 1.0 : 0.0)
                            .offset(y: isAppearing ? 0 : 20)
                        
                        // Stats Cards
                        statsSection
                            .opacity(isAppearing ? 1.0 : 0.0)
                            .offset(y: isAppearing ? 0 : 20)
                        
                        // Recent Activity
                        recentActivityCard
                            .opacity(isAppearing ? 1.0 : 0.0)
                            .offset(y: isAppearing ? 0 : 20)
                        
                        // Premium Teaser (for free users)
                        premiumTeaser
                            .opacity(isAppearing ? 1.0 : 0.0)
                            .offset(y: isAppearing ? 0 : 20)
                        
                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
                .onAppear {
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                        isAppearing = true
                    }
                }
                .task {
                    await loadData()
                }
                .overlay {
                    if viewModel.showSuccessMessage {
                        VStack {
                            Spacer()
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                Text("Duygu durumun kaydedildi! 🎉")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(Color.primaryText(for: colorScheme))
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.cardBackground(for: colorScheme))
                                    .shadow(color: Color.black.opacity(0.2), radius: 20, y: 10)
                            )
                            .padding(.bottom, 100)
                        }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .animation(.spring(), value: viewModel.showSuccessMessage)
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }
    
    // MARK: - Functions
    private func loadData() async {
        guard let userId = authViewModel.currentUser?.id else { return }
        
        await viewModel.checkTodayMood(userId: userId)
        await viewModel.loadWeeklyStats(userId: userId)
        await viewModel.updateStreak(userId: userId)
    }
    
    private func saveMood() async {
        guard let userId = authViewModel.currentUser?.id,
              let mood = selectedMood else { return }
        
        await viewModel.saveMoodEntry(
            userId: userId,
            emoji: mood.emoji,
            moodName: mood.name,
            note: moodNote.isEmpty ? nil : moodNote
        )
        
        // Reset form
        withAnimation {
            selectedMood = nil
            moodNote = ""
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Merhaba 👋")
                        .font(.subheadline)
                        .foregroundColor(Color.secondaryText(for: colorScheme))
                    
                    Text(authViewModel.currentUser?.email?.components(separatedBy: "@").first?.capitalized ?? "Kullanıcı")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(Color.primaryText(for: colorScheme))
                }
                
                Spacer()
                
                // Streak indicator
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(.orange)
                        .font(.body)
                    Text("\(viewModel.currentStreak)")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(Color.primaryText(for: colorScheme))
                    Text("gün")
                        .font(.caption)
                        .foregroundColor(Color.secondaryText(for: colorScheme))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(Color.orange.opacity(0.15))
                )
                .animation(.spring(), value: viewModel.currentStreak)
                
                // Profile button
                Button(action: {}) {
                    Circle()
                        .fill(Color.Gradients.primaryGradient)
                        .frame(width: 44, height: 44)
                        .overlay(
                            Image(systemName: "person.fill")
                                .foregroundColor(.white)
                        )
                }
            }
            
            // Date and time
            HStack(spacing: 8) {
                Image(systemName: "calendar")
                    .font(.caption)
                Text(Date().formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                Circle()
                    .fill(Color.secondaryText(for: colorScheme))
                    .frame(width: 3, height: 3)
                Text("Hafta içi")
                    .font(.caption)
            }
            .foregroundColor(Color.secondaryText(for: colorScheme))
        }
    }
    
    // MARK: - Mood Widget
    private var moodWidget: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Bugün Nasıl Hissediyorsun?")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(Color.primaryText(for: colorScheme))
            
            // Emoji seçimi - daha büyük ve interaktif
            HStack(spacing: 12) {
                ForEach(moods, id: \.emoji) { mood in
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                            selectedMood = mood
                        }
                        HapticManager.shared.mediumImpact()
                    }) {
                        VStack(spacing: 8) {
                            Text(mood.emoji)
                                .font(.system(size: selectedMood?.emoji == mood.emoji ? 40 : 36))
                                .scaleEffect(selectedMood?.emoji == mood.emoji ? 1.1 : 1.0)
                            
                            Text(mood.name)
                                .font(.caption2)
                                .fontWeight(selectedMood?.emoji == mood.emoji ? .semibold : .regular)
                                .foregroundColor(selectedMood?.emoji == mood.emoji ? Color.primaryText(for: colorScheme) : Color.secondaryText(for: colorScheme))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(selectedMood?.emoji == mood.emoji ? 
                                    Color.appAccent.opacity(0.15) : 
                                    Color.clear)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .strokeBorder(
                                            selectedMood?.emoji == mood.emoji ? 
                                                Color.appAccent : 
                                                Color.secondaryText(for: colorScheme).opacity(0.2),
                                            lineWidth: selectedMood?.emoji == mood.emoji ? 2 : 1
                                        )
                                )
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            
            // Quick note input (opsiyonel not ekleme)
            if selectedMood != nil {
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        Image(systemName: "text.bubble")
                            .foregroundColor(Color.secondaryText(for: colorScheme))
                        TextField("Bir not ekle (opsiyonel)", text: $moodNote)
                            .textFieldStyle(.plain)
                            .foregroundColor(Color.primaryText(for: colorScheme))
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.secondaryText(for: colorScheme).opacity(0.1))
                    )
                    
                    // Save button
                    Button(action: {
                        Task {
                            await saveMood()
                        }
                    }) {
                        HStack {
                            if viewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.8)
                            } else {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.body)
                                Text("Kaydet")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                            }
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.Gradients.primaryGradient)
                        )
                    }
                    .disabled(viewModel.isLoading)
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.cardBackground(for: colorScheme))
                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.2 : 0.05), radius: 15, x: 0, y: 5)
        )
    }
    
    private let moods = [
        (emoji: "😊", name: "Mutlu"),
        (emoji: "😐", name: "Normal"),
        (emoji: "😔", name: "Üzgün"),
        (emoji: "😰", name: "Kaygılı"),
        (emoji: "😌", name: "Sakin")
    ]
    
    // MARK: - Quick Stats Section
    private var quickStatsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Bu Hafta")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(Color.primaryText(for: colorScheme))
                .padding(.horizontal, 20)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    // Toplam konuşma süresi
                    QuickStatCard(
                        icon: "clock.fill",
                        iconColor: .blue,
                        value: viewModel.weeklyStats?.formattedTime ?? "0sa 0dk",
                        label: "Konuşma Süresi",
                        trend: viewModel.weeklyStats?.trend ?? "+0%",
                        colorScheme: colorScheme
                    )
                    
                    // Mesaj sayısı
                    QuickStatCard(
                        icon: "message.fill",
                        iconColor: .green,
                        value: "\(viewModel.weeklyStats?.totalConversations ?? 0)",
                        label: "Mesaj",
                        trend: "+23%",
                        colorScheme: colorScheme
                    )
                    
                    // Duygu durumu ortalaması
                    QuickStatCard(
                        icon: "heart.fill",
                        iconColor: .pink,
                        value: String(format: "%.1f/10", viewModel.weeklyStats?.averageScore ?? 0),
                        label: "Ortalama Ruh Hali",
                        trend: "+1.2",
                        colorScheme: colorScheme
                    )
                    
                    // Başarım sayısı
                    QuickStatCard(
                        icon: "trophy.fill",
                        iconColor: .orange,
                        value: "\(viewModel.weeklyStats?.newBadges ?? 0)",
                        label: "Yeni Rozet",
                        trend: "Yeni!",
                        colorScheme: colorScheme
                    )
                }
                .padding(.horizontal, 20)
            }
        }
    }
    
    // MARK: - Daily Goal Section
    private var dailyGoalSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Günlük Hedef")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(Color.primaryText(for: colorScheme))
            
            VStack(spacing: 16) {
                // Progress bar
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("3 / 5 dakika sohbet")
                            .font(.subheadline)
                            .foregroundColor(Color.primaryText(for: colorScheme))
                        Spacer()
                        Text("60%")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.purple)
                    }
                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            // Background
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.secondaryText(for: colorScheme).opacity(0.2))
                                .frame(height: 8)
                            
                            // Progress
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.Gradients.primaryGradient)
                                .frame(width: geometry.size.width * 0.6, height: 8)
                                .animation(.spring(), value: 0.6)
                        }
                    }
                    .frame(height: 8)
                }
                
                // Motivational message
                HStack(spacing: 8) {
                    Image(systemName: "sparkles")
                        .foregroundColor(.yellow)
                    Text("2 dakika daha sohbet et ve günlük hedefini tamamla!")
                        .font(.caption)
                        .foregroundColor(Color.secondaryText(for: colorScheme))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.yellow.opacity(0.1))
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.cardBackground(for: colorScheme))
                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.2 : 0.05), radius: 15, x: 0, y: 5)
        )
    }
    
    // MARK: - Stats Section
    private var statsSection: some View {
        HStack(spacing: 16) {
            StatCard(
                icon: "flame.fill",
                value: "0",
                label: "Gün Serisi",
                color: .orange,
                colorScheme: colorScheme
            )
            
            StatCard(
                icon: "message.fill",
                value: "0",
                label: "Konuşma",
                color: .blue,
                colorScheme: colorScheme
            )
        }
    }
    
    // MARK: - Quick Chat Button
    private var quickChatButton: some View {
        Button {
            HapticManager.shared.lightImpact()
            selectedTab = 1 // Navigate to chat tab
        } label: {
            HStack(spacing: 16) {
                Circle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 50, height: 50)
                    .overlay(
                        Image(systemName: "message.fill")
                            .font(.title3)
                            .foregroundColor(.white)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Hızlı Sohbet Başlat")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text("7/24 duygusal destek")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Spacer()
                
                Image(systemName: "arrow.right")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.Gradients.primaryGradient)
                    .shadow(color: Color.appAccent.opacity(0.3), radius: 15, x: 0, y: 8)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
    
    // MARK: - Premium Teaser
    private var premiumTeaser: some View {
        Button(action: {
            // Show premium upgrade
            HapticManager.shared.lightImpact()
        }) {
            HStack(spacing: 12) {
                Image(systemName: "crown.fill")
                    .foregroundColor(.yellow)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Premium'a Geç")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    Text("Sınırsız sohbet + Haftalık raporlar")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Spacer()
                
                Image(systemName: "arrow.right")
                    .font(.headline)
                    .foregroundColor(.white)
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [Color.yellow, Color.orange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color.orange.opacity(0.3), radius: 15, x: 0, y: 8)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
    
    // MARK: - Recent Activity Card
    private var recentActivityCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Son Aktiviteler")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.primaryText(for: colorScheme))
                
                Spacer()
                
                Button(action: {}) {
                    Text("Tümü")
                        .font(.subheadline)
                        .foregroundColor(.purple)
                }
            }
            
            VStack(spacing: 12) {
                // Son konuşma
                ActivityCard(
                    icon: "message.fill",
                    iconColor: .blue,
                    title: "Son Konuşma",
                    subtitle: "2 saat önce",
                    detail: "15 dakika sürdü",
                    emoji: "😊",
                    colorScheme: colorScheme
                )
                
                // Rozet kazanıldı
                ActivityCard(
                    icon: "trophy.fill",
                    iconColor: .orange,
                    title: "Yeni Rozet!",
                    subtitle: "Dün",
                    detail: "7 Günlük Seri",
                    emoji: "🔥",
                    colorScheme: colorScheme
                )
                
                // Haftalık rapor
                ActivityCard(
                    icon: "doc.text.fill",
                    iconColor: .green,
                    title: "Haftalık Rapor Hazır",
                    subtitle: "3 gün önce",
                    detail: "Premium özellik",
                    isPremium: true,
                    colorScheme: colorScheme
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.cardBackground(for: colorScheme))
                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.2 : 0.05), radius: 15, x: 0, y: 5)
        )
    }
}

// MARK: - Activity Card Component
struct ActivityCard: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    let detail: String
    var emoji: String? = nil
    var isPremium: Bool = false
    let colorScheme: ColorScheme
    
    var body: some View {
        HStack(spacing: 12) {
            // Icon
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 44, height: 44)
                
                Image(systemName: icon)
                    .foregroundColor(iconColor)
                    .font(.body)
            }
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.primaryText(for: colorScheme))
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(Color.secondaryText(for: colorScheme))
            }
            
            Spacer()
            
            // Right side
            if let emoji = emoji {
                Text(emoji)
                    .font(.title2)
            }
            
            if isPremium {
                Image(systemName: "crown.fill")
                    .foregroundColor(.yellow)
                    .font(.caption)
            }
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(Color.secondaryText(for: colorScheme))
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.secondaryText(for: colorScheme).opacity(0.05))
        )
    }
}

// MARK: - Quick Stat Card Component
struct QuickStatCard: View {
    let icon: String
    let iconColor: Color
    let value: String
    let label: String
    let trend: String
    let colorScheme: ColorScheme
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(iconColor)
                    .font(.title3)
                Spacer()
                Text(trend)
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundColor(.green)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        Capsule()
                            .fill(Color.green.opacity(0.15))
                    )
            }
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Color.primaryText(for: colorScheme))
            
            Text(label)
                .font(.caption)
                .foregroundColor(Color.secondaryText(for: colorScheme))
        }
        .padding()
        .frame(width: 140)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.cardBackground(for: colorScheme))
                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.2 : 0.05), radius: 10, x: 0, y: 4)
        )
    }
}

// MARK: - Stat Card Component
struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    let colorScheme: ColorScheme
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Circle()
                .fill(color.opacity(0.15))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: icon)
                        .foregroundColor(color)
                        .font(.title3)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(Color.primaryText(for: colorScheme))
                
                Text(label)
                    .font(.caption)
                    .foregroundColor(Color.secondaryText(for: colorScheme))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.cardBackground(for: colorScheme))
                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.2 : 0.05), radius: 15, x: 0, y: 5)
        )
    }
}

// MARK: - Mood Button
struct MoodButton: View {
    let mood: (emoji: String, name: String)
    let colorScheme: ColorScheme
    @State private var isPressed = false
    
    var body: some View {
        Button {
            HapticManager.shared.lightImpact()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation {
                    isPressed = false
                }
            }
        } label: {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(isPressed ? Color.appAccent.opacity(0.2) : Color.appAccent.opacity(0.1))
                        .frame(width: 56, height: 56)
                    
                    Text(mood.emoji)
                        .font(.system(size: 28))
                }
                .shadow(color: isPressed ? Color.appAccent.opacity(0.3) : Color.black.opacity(0.08), radius: isPressed ? 10 : 6, x: 0, y: isPressed ? 4 : 3)
                
                Text(mood.name)
                    .font(.caption2)
                    .fontWeight(.medium)
                    .foregroundColor(Color.secondaryText(for: colorScheme))
            }
            .scaleEffect(isPressed ? 0.94 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Scale Button Style
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

#Preview {
    HomeView(selectedTab: .constant(0))
        .environmentObject(AuthViewModel())
}
