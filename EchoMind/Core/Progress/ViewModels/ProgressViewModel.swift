//
//  ProgressViewModel.swift
//  EchoMind
//
//  Created on 2025
//

import Foundation
import SwiftUI
import Supabase
import Combine

class ProgressViewModel: ObservableObject {
    
    @Published var emotionLogs: [EmotionLog] = []
    @Published var conversations: [Conversation] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let database = DatabaseService.shared
    private let cacheManager = CacheManager.shared
    
    var userId: UUID?
    
    // MARK: - Computed Properties
    var totalConversations: Int {
        conversations.count
    }
    
    var currentStreak: Int {
        calculateStreak()
    }
    
    var weeklyEmotions: [EmotionData] {
        getWeeklyEmotions()
    }
    
    var dominantEmotion: String {
        getDominantEmotion()
    }
    
    // MARK: - Load Data
    @MainActor
    func loadData() async {
        guard let userId = userId else { return }
        
        isLoading = true
        errorMessage = nil
        
        // Load from cache first
        if let cachedConversations = cacheManager.getCachedConversations() {
            conversations = cachedConversations
        }
        if let cachedLogs = cacheManager.getCachedEmotionLogs() {
            emotionLogs = cachedLogs
        }
        
        // Then fetch from server
        do {
            // Load conversations
            let fetchedConversations = try await database.getConversations(userId: userId)
            conversations = fetchedConversations
            cacheManager.cacheConversations(fetchedConversations)
            
            // Load emotion logs
            let fetchedLogs = try await database.getEmotionLogs(userId: userId)
            emotionLogs = fetchedLogs
            cacheManager.cacheEmotionLogs(fetchedLogs)
            
        } catch {
            print("❌ Error loading progress data: \(error)")
            
            // If we have cached data, use it
            if conversations.isEmpty && emotionLogs.isEmpty {
                errorMessage = "Veriler yüklenemedi"
            }
        }
        
        isLoading = false
    }
    
    // MARK: - Calculate Streak
    private func calculateStreak() -> Int {
        guard !conversations.isEmpty else { return 0 }
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        var streak = 0
        var currentDate = today
        
        for _ in 0..<30 { // Son 30 günü kontrol et
            let hasConversation = conversations.contains { conversation in
                calendar.isDate(conversation.lastMessageAt, inSameDayAs: currentDate)
            }
            
            if hasConversation {
                streak += 1
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate)!
            } else {
                break
            }
        }
        
        return streak
    }
    
    // MARK: - Get Weekly Emotions
    private func getWeeklyEmotions() -> [EmotionData] {
        let calendar = Calendar.current
        let today = Date()
        
        var weekData: [EmotionData] = []
        
        for i in 0..<7 {
            let date = calendar.date(byAdding: .day, value: -i, to: today)!
            let dayLogs = emotionLogs.filter { log in
                calendar.isDate(log.loggedAt, inSameDayAs: date)
            }
            
            let averageIntensity = dayLogs.isEmpty ? 0 : dayLogs.map { $0.intensity }.reduce(0, +) / Double(dayLogs.count)
            
            weekData.append(EmotionData(
                date: date,
                intensity: averageIntensity,
                emotion: dayLogs.first?.emotionType ?? "neutral"
            ))
        }
        
        return weekData.reversed()
    }
    
    // MARK: - Get Dominant Emotion
    private func getDominantEmotion() -> String {
        guard !emotionLogs.isEmpty else { return "😊 Mutlu" }
        
        let emotionCounts = Dictionary(grouping: emotionLogs, by: { $0.emotionType })
            .mapValues { $0.count }
        
        let dominant = emotionCounts.max(by: { $0.value < $1.value })?.key ?? "happy"
        
        switch dominant {
        case "happy": return "😊 Mutlu"
        case "sad": return "😔 Üzgün"
        case "anxious": return "😰 Kaygılı"
        case "calm": return "😌 Sakin"
        case "angry": return "😠 Kızgın"
        default: return "😐 Normal"
        }
    }
}

// MARK: - Emotion Data Model
struct EmotionData: Identifiable {
    let id = UUID()
    let date: Date
    let intensity: Double
    let emotion: String
    
    var dayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: date)
    }
}
