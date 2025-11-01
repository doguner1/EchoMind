//
//  Constants.swift
//  EchoMind
//
//  Created on 2025
//

import Foundation

struct Constants {
    
    // MARK: - App Info
    struct App {
        static let name = "EchoMind"
        static let version = "1.0.0"
        static let buildNumber = "1"
    }
    
    // MARK: - API Configuration
    struct API {
        static let baseURL = "https://your-backend-url.com/api"
        static let timeout: TimeInterval = 30.0
        static let maxRetries = 3
    }
    
    // MARK: - OpenAI Configuration
    struct OpenAI {
        static let model = "gpt-4"
        static let temperature: Double = 0.7
        static let maxTokens = 150
        static let maxContextMessages = 10
    }
    
    // MARK: - User Limits
    struct Limits {
        static let freeMessagesPerDay = 10
        static let maxMessageLength = 1000
        static let maxConversationTitle = 255
        static let minPasswordLength = 8
    }
    
    // MARK: - Animation Durations
    struct Animation {
        static let short: Double = 0.2
        static let medium: Double = 0.3
        static let long: Double = 0.5
        static let chartRender: Double = 1.5
        static let typingIndicator: Double = 0.6
    }
    
    // MARK: - UI Constants
    struct UI {
        static let cornerRadius: CGFloat = 16
        static let buttonCornerRadius: CGFloat = 12
        static let cardPadding: CGFloat = 16
        static let sectionSpacing: CGFloat = 20
        static let minimumTapTarget: CGFloat = 44
    }
    
    // MARK: - Notification Identifiers
    struct Notifications {
        static let dailyReminder = "daily_reminder"
        static let weeklyReport = "weekly_report"
        static let streakEncouragement = "streak_encouragement"
        static let achievementUnlocked = "achievement_unlocked"
    }
    
    // MARK: - Achievement Types
    struct Achievements {
        static let firstConversation = "first_conversation"
        static let sevenDayStreak = "7_day_streak"
        static let fiftyMessages = "50_messages"
        static let firstPositiveWeek = "first_positive_week"
    }
    
    // MARK: - Emotion Categories
    struct Emotions {
        static let categories = ["happy", "sad", "anxious", "angry", "neutral", "calm"]
        static let positiveThreshold: Double = 0.6
        static let negativeThreshold: Double = 0.4
    }
    
    // MARK: - Crisis Keywords (Turkish)
    struct CrisisKeywords {
        static let keywords = [
            "intihar",
            "canıma kıymak",
            "kendime zarar",
            "ölmek istiyorum",
            "yaşamak istemiyorum"
        ]
        static let helplineNumber = "182" // Alo 182 - Turkey Crisis Hotline
        static let helplineMessage = "Lütfen profesyonel yardım alın. Acil destek için: 182 (Alo 182)"
    }
    
    // MARK: - Storage Keys
    struct StorageKeys {
        static let authToken = "auth_token"
        static let refreshToken = "refresh_token"
        static let userId = "user_id"
        static let userEmail = "user_email"
        static let isDarkMode = "is_dark_mode"
        static let notificationsEnabled = "notifications_enabled"
        static let dailyReminderTime = "daily_reminder_time"
    }
    
    // MARK: - Audio Configuration
    struct Audio {
        static let maxRecordingDuration: TimeInterval = 120.0 // 2 minutes
        static let audioFormat = "m4a"
        static let sampleRate: Double = 44100.0
    }
    
    // MARK: - Premium Features
    struct Premium {
        static let monthlyProductID = "com.echomind.premium.monthly"
        static let yearlyProductID = "com.echomind.premium.yearly"
    }
    
    // MARK: - URLs
    struct URLs {
        static let privacyPolicy = "https://echomind.app/privacy"
        static let termsOfService = "https://echomind.app/terms"
        static let support = "https://echomind.app/support"
    }
}
