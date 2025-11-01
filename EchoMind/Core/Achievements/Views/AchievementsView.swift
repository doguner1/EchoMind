//
//  AchievementsView.swift
//  EchoMind
//
//  Created on 2025
//

import SwiftUI

struct AchievementsView: View {
    @State private var achievements = Achievement.allAchievements
    @Environment(\.colorScheme) var colorScheme
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground(for: colorScheme)
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Header Stats
                        statsHeader
                        
                        // Achievements Grid
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(achievements) { achievement in
                                AchievementCard(achievement: achievement, colorScheme: colorScheme)
                            }
                        }
                        
                        Spacer(minLength: 20)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                }
            }
            .navigationTitle("Başarılar")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // MARK: - Stats Header
    private var statsHeader: some View {
        HStack(spacing: 20) {
            VStack(spacing: 8) {
                Text("\(achievements.filter { $0.isUnlocked }.count)")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(Color.primaryText(for: colorScheme))
                
                Text("Kazanılan")
                    .font(.caption)
                    .foregroundColor(Color.secondaryText(for: colorScheme))
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.cardBackground(for: colorScheme))
            .cornerRadius(16)
            
            VStack(spacing: 8) {
                Text("\(achievements.count)")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(Color.primaryText(for: colorScheme))
                
                Text("Toplam")
                    .font(.caption)
                    .foregroundColor(Color.secondaryText(for: colorScheme))
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.cardBackground(for: colorScheme))
            .cornerRadius(16)
        }
    }
}

// MARK: - Achievement Card
struct AchievementCard: View {
    let achievement: Achievement
    let colorScheme: ColorScheme
    
    var body: some View {
        VStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(
                        achievement.isUnlocked
                            ? LinearGradient(colors: [Color.appAccent, Color.appAccent.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing)
                            : LinearGradient(colors: [Color.gray.opacity(0.2)], startPoint: .leading, endPoint: .trailing)
                    )
                    .frame(width: 80, height: 80)
                
                Image(systemName: achievement.icon)
                    .font(.system(size: 36))
                    .foregroundColor(achievement.isUnlocked ? .white : Color.gray)
                
                if !achievement.isUnlocked {
                    Image(systemName: "lock.fill")
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding(6)
                        .background(Color.gray)
                        .clipShape(Circle())
                        .offset(x: 25, y: 25)
                }
            }
            
            // Title & Description
            VStack(spacing: 4) {
                Text(achievement.title)
                    .font(.headline)
                    .foregroundColor(Color.primaryText(for: colorScheme))
                    .multilineTextAlignment(.center)
                
                Text(achievement.description)
                    .font(.caption)
                    .foregroundColor(Color.secondaryText(for: colorScheme))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            
            // Progress Bar
            if !achievement.isUnlocked {
                VStack(spacing: 4) {
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.gray.opacity(0.2))
                                .frame(height: 6)
                            
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.appAccent)
                                .frame(width: geometry.size.width * achievement.progressPercentage, height: 6)
                        }
                    }
                    .frame(height: 6)
                    
                    Text("\(achievement.progress)/\(achievement.requirement)")
                        .font(.caption2)
                        .foregroundColor(Color.secondaryText(for: colorScheme))
                }
            } else {
                Text("✓ Tamamlandı")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.green)
            }
        }
        .padding()
        .background(Color.cardBackground(for: colorScheme))
        .cornerRadius(20)
        .shadow(color: Color.Shadow.light, radius: 8, x: 0, y: 4)
    }
}

#Preview {
    AchievementsView()
}
