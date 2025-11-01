//
//  HomeViewModel.swift
//  EchoMind
//
//  Created on 2025
//

import Foundation
import SwiftUI
import Combine
import Supabase

@MainActor
class HomeViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showSuccessMessage = false
    @Published var todayMoodEntry: MoodEntry?
    @Published var currentStreak: Int = 0
    @Published var weeklyStats: WeeklyStats?
    
    private var supabase: SupabaseClient {
        DatabaseService.shared.client
    }
    
    // MARK: - Mood Entry
    func saveMoodEntry(userId: UUID, emoji: String, moodName: String, note: String?) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let score = MoodEntry.scoreForMood(moodName)
            let entry = MoodEntry(
                userId: userId,
                emoji: emoji,
                moodName: moodName,
                note: note,
                score: score
            )
            
            // Supabase'e kaydet
            try await supabase
                .from("mood_entries")
                .insert(entry)
                .execute()
            
            todayMoodEntry = entry
            showSuccessMessage = true
            
            // Success haptic
            HapticManager.shared.successImpact()
            
            // Stats'ı güncelle
            await loadWeeklyStats(userId: userId)
            await updateStreak(userId: userId)
            
            // 2 saniye sonra success mesajını kapat
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            showSuccessMessage = false
            
        } catch {
            errorMessage = "Duygu durumu kaydedilemedi: \(error.localizedDescription)"
            HapticManager.shared.errorImpact()
        }
        
        isLoading = false
    }
    
    // MARK: - Check Today's Mood
    func checkTodayMood(userId: UUID) async {
        do {
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: Date())
            
            let response = try await supabase
                .from("mood_entries")
                .select()
                .eq("user_id", value: userId.uuidString)
                .gte("created_at", value: today.ISO8601Format())
                .order("created_at", ascending: false)
                .limit(1)
                .execute()
            
            let entries = try JSONDecoder().decode([MoodEntry].self, from: response.data)
            todayMoodEntry = entries.first
            
        } catch {
            print("Error checking today's mood: \(error)")
        }
    }
    
    // MARK: - Weekly Stats
    func loadWeeklyStats(userId: UUID) async {
        do {
            let calendar = Calendar.current
            let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date())!
            
            let response = try await supabase
                .from("mood_entries")
                .select()
                .eq("user_id", value: userId.uuidString)
                .gte("created_at", value: weekAgo.ISO8601Format())
                .execute()
            
            let entries = try JSONDecoder().decode([MoodEntry].self, from: response.data)
            
            // Calculate stats
            let totalEntries = entries.count
            let averageScore = entries.isEmpty ? 0 : entries.map { $0.score }.reduce(0, +) / Double(entries.count)
            let totalMinutes = totalEntries * 5 // Her entry ortalama 5 dakika
            
            weeklyStats = WeeklyStats(
                totalConversations: totalEntries,
                totalMinutes: totalMinutes,
                averageScore: averageScore,
                newBadges: 0 // TODO: Badge sistemini ekle
            )
            
        } catch {
            print("Error loading weekly stats: \(error)")
        }
    }
    
    // MARK: - Streak
    func updateStreak(userId: UUID) async {
        do {
            let response = try await supabase
                .from("mood_entries")
                .select()
                .eq("user_id", value: userId.uuidString)
                .order("created_at", ascending: false)
                .execute()
            
            let entries = try JSONDecoder().decode([MoodEntry].self, from: response.data)
            
            print("📊 Total entries fetched: \(entries.count)")
            
            // Group entries by date
            let calendar = Calendar.current
            var entriesByDate: [Date: [MoodEntry]] = [:]
            
            for entry in entries {
                let date = calendar.startOfDay(for: entry.createdAt)
                if entriesByDate[date] == nil {
                    entriesByDate[date] = []
                }
                entriesByDate[date]?.append(entry)
            }
            
            print("📅 Entries by date: \(entriesByDate.keys.map { $0.formatted(date: .abbreviated, time: .omitted) })")
            
            // Calculate streak (consecutive days)
            var streak = 0
            var currentDate = calendar.startOfDay(for: Date())
            
            print("🔍 Starting from: \(currentDate.formatted(date: .abbreviated, time: .omitted))")
            
            while entriesByDate[currentDate] != nil {
                streak += 1
                print("✅ Day \(streak): \(currentDate.formatted(date: .abbreviated, time: .omitted))")
                guard let previousDate = calendar.date(byAdding: .day, value: -1, to: currentDate) else {
                    break
                }
                currentDate = previousDate
            }
            
            print("🔥 Final streak: \(streak)")
            currentStreak = streak
            
        } catch {
            print("❌ Error updating streak: \(error)")
        }
    }
}

// MARK: - Weekly Stats Model
struct WeeklyStats {
    let totalConversations: Int
    let totalMinutes: Int
    let averageScore: Double
    let newBadges: Int
    
    var formattedTime: String {
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        return "\(hours)sa \(minutes)dk"
    }
    
    var trend: String {
        if averageScore >= 7.5 {
            return "+23%"
        } else if averageScore >= 5.0 {
            return "+15%"
        } else {
            return "+8%"
        }
    }
}
