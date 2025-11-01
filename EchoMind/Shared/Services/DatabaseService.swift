//
//  DatabaseService.swift
//  EchoMind
//
//  Created on 2025
//

import Foundation
import Supabase

class DatabaseService {
    
    static let shared = DatabaseService()
    
    let client: SupabaseClient // Make it public for direct access
    
    private init() {
        self.client = SupabaseClient(
            supabaseURL: URL(string: ConfigManager.supabaseURL)!,
            supabaseKey: ConfigManager.supabaseAnonKey
        )
    }
    
    // MARK: - Auth
    func signUp(email: String, password: String, fullName: String) async throws -> User {
        let response = try await client.auth.signUp(
            email: email,
            password: password
        )
        
        let user = response.user
        
        // Kullanıcı profilini oluştur
        try await createUserProfile(userId: user.id, email: email, fullName: fullName)
        
        return user
    }
    
    func signIn(email: String, password: String) async throws -> User {
        let response = try await client.auth.signIn(
            email: email,
            password: password
        )
        
        return response.user
    }
    
    func signOut() async throws {
        try await client.auth.signOut()
    }
    
    func getCurrentUser() async throws -> User? {
        try await client.auth.session.user
    }
    
    // MARK: - User Profile
    private func createUserProfile(userId: UUID, email: String, fullName: String) async throws {
        struct UserInsert: Encodable {
            let id: String
            let email: String
            let full_name: String
            let subscription_type: String
        }
        
        let profile = UserInsert(
            id: userId.uuidString,
            email: email,
            full_name: fullName,
            subscription_type: "free"
        )
        
        try await client.from("users")
            .insert(profile)
            .execute()
    }
    
    func getUserProfile(userId: UUID) async throws -> UserProfile {
        let response: [UserProfile] = try await client.from("users")
            .select()
            .eq("id", value: userId.uuidString)
            .execute()
            .value
        
        guard let profile = response.first else {
            throw DatabaseError.userNotFound
        }
        
        return profile
    }
    
    // MARK: - Conversations
    func createConversation(userId: UUID) async throws -> Conversation {
        struct ConversationInsert: Encodable {
            let user_id: String
            let title: String
        }
        
        let conversation = ConversationInsert(
            user_id: userId.uuidString,
            title: "Yeni Konuşma"
        )
        
        let response: [Conversation] = try await client.from("conversations")
            .insert(conversation)
            .select()
            .execute()
            .value
        
        guard let newConversation = response.first else {
            throw DatabaseError.createFailed
        }
        
        return newConversation
    }
    
    func getConversations(userId: UUID) async throws -> [Conversation] {
        let response: [Conversation] = try await client.from("conversations")
            .select()
            .eq("user_id", value: userId.uuidString)
            .eq("is_archived", value: false)
            .order("last_message_at", ascending: false)
            .execute()
            .value
        
        return response
    }
    
    // MARK: - Messages
    func sendMessage(conversationId: UUID, content: String, senderType: String) async throws -> Message {
        struct MessageInsert: Encodable {
            let conversation_id: String
            let sender_type: String
            let content: String
        }
        
        let message = MessageInsert(
            conversation_id: conversationId.uuidString,
            sender_type: senderType,
            content: content
        )
        
        let response: [Message] = try await client.from("messages")
            .insert(message)
            .select()
            .execute()
            .value
        
        guard let newMessage = response.first else {
            throw DatabaseError.createFailed
        }
        
        // Conversation'ın last_message_at'ini güncelle
        try await updateConversationTimestamp(conversationId: conversationId)
        
        return newMessage
    }
    
    func getMessages(conversationId: UUID) async throws -> [Message] {
        let response: [Message] = try await client.from("messages")
            .select()
            .eq("conversation_id", value: conversationId.uuidString)
            .order("created_at", ascending: true)
            .execute()
            .value
        
        return response
    }
    
    private func updateConversationTimestamp(conversationId: UUID) async throws {
        struct TimestampUpdate: Encodable {
            let last_message_at: String
        }
        
        let update = TimestampUpdate(
            last_message_at: ISO8601DateFormatter().string(from: Date())
        )
        
        try await client.from("conversations")
            .update(update)
            .eq("id", value: conversationId.uuidString)
            .execute()
    }
    
    // MARK: - Emotion Logs
    func logEmotion(userId: UUID, emotionType: String, intensity: Double, note: String?) async throws {
        struct EmotionLogInsert: Encodable {
            let user_id: String
            let emotion_type: String
            let intensity: Double
            let note: String
        }
        
        let log = EmotionLogInsert(
            user_id: userId.uuidString,
            emotion_type: emotionType,
            intensity: intensity,
            note: note ?? ""
        )
        
        try await client.from("emotion_logs")
            .insert(log)
            .execute()
    }
    
    func getEmotionLogs(userId: UUID, days: Int = 7) async throws -> [EmotionLog] {
        let startDate = Calendar.current.date(byAdding: .day, value: -days, to: Date())!
        
        let response: [EmotionLog] = try await client.from("emotion_logs")
            .select()
            .eq("user_id", value: userId.uuidString)
            .gte("logged_at", value: ISO8601DateFormatter().string(from: startDate))
            .order("logged_at", ascending: false)
            .execute()
            .value
        
        return response
    }
}

// MARK: - Errors
enum DatabaseError: Error {
    case authFailed
    case userNotFound
    case createFailed
    case networkError
    case unknown
}

// MARK: - Models
struct UserProfile: Codable {
    let id: UUID
    let email: String
    let fullName: String?
    let avatarUrl: String?
    let subscriptionType: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case email
        case fullName = "full_name"
        case avatarUrl = "avatar_url"
        case subscriptionType = "subscription_type"
    }
}

struct Conversation: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let title: String?
    let startedAt: Date
    let lastMessageAt: Date
    let isArchived: Bool
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case title
        case startedAt = "started_at"
        case lastMessageAt = "last_message_at"
        case isArchived = "is_archived"
    }
}

struct Message: Codable, Identifiable {
    let id: UUID
    let conversationId: UUID
    let senderType: String
    let content: String
    let audioUrl: String?
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case conversationId = "conversation_id"
        case senderType = "sender_type"
        case content
        case audioUrl = "audio_url"
        case createdAt = "created_at"
    }
}

struct EmotionLog: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let emotionType: String
    let intensity: Double
    let note: String?
    let loggedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case emotionType = "emotion_type"
        case intensity
        case note
        case loggedAt = "logged_at"
    }
}
