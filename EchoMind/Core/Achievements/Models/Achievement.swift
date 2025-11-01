//
//  Achievement.swift
//  EchoMind
//
//  Created on 2025
//

import Foundation

struct Achievement: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let icon: String
    let requirement: Int
    var progress: Int
    var isUnlocked: Bool
    
    var progressPercentage: Double {
        min(Double(progress) / Double(requirement), 1.0)
    }
}

// MARK: - Predefined Achievements
extension Achievement {
    static let allAchievements: [Achievement] = [
        Achievement(
            id: "first_conversation",
            title: "İlk Konuşma",
            description: "İlk sohbetini tamamladın",
            icon: "message.fill",
            requirement: 1,
            progress: 0,
            isUnlocked: false
        ),
        Achievement(
            id: "week_streak",
            title: "7 Günlük Seri",
            description: "7 gün üst üste konuştun",
            icon: "flame.fill",
            requirement: 7,
            progress: 0,
            isUnlocked: false
        ),
        Achievement(
            id: "fifty_messages",
            title: "50 Mesaj",
            description: "50 mesaj gönderdin",
            icon: "bubble.left.and.bubble.right.fill",
            requirement: 50,
            progress: 0,
            isUnlocked: false
        ),
        Achievement(
            id: "positive_week",
            title: "İlk Pozitif Hafta",
            description: "Bir hafta boyunca pozitif duygu durumu",
            icon: "sun.max.fill",
            requirement: 7,
            progress: 0,
            isUnlocked: false
        ),
        Achievement(
            id: "month_streak",
            title: "30 Günlük Seri",
            description: "30 gün üst üste konuştun",
            icon: "star.fill",
            requirement: 30,
            progress: 0,
            isUnlocked: false
        )
    ]
}
