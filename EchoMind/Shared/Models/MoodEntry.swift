//
//  MoodEntry.swift
//  EchoMind
//
//  Created on 2025
//

import Foundation

struct MoodEntry: Identifiable, Codable {
    let id: UUID
    let userId: UUID
    let emoji: String
    let moodName: String
    let note: String?
    let createdAt: Date
    let score: Double // 0-10 arası skor
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case emoji
        case moodName = "mood_name"
        case note
        case createdAt = "created_at"
        case score
    }
    
    init(id: UUID = UUID(), userId: UUID, emoji: String, moodName: String, note: String?, score: Double) {
        self.id = id
        self.userId = userId
        self.emoji = emoji
        self.moodName = moodName
        self.note = note
        self.createdAt = Date()
        self.score = score
    }
}

// Mood kategorileri ve skorları
extension MoodEntry {
    static func scoreForMood(_ moodName: String) -> Double {
        switch moodName {
        case "Mutlu": return 9.0
        case "Normal": return 6.0
        case "Üzgün": return 3.0
        case "Kaygılı": return 4.0
        case "Sakin": return 7.5
        default: return 5.0
        }
    }
}
