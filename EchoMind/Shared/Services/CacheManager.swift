//
//  CacheManager.swift
//  EchoMind
//
//  Created on 2025
//

import Foundation
import Combine
import Supabase

class CacheManager: ObservableObject {
    
    static let shared = CacheManager()
    
    @Published var isOffline = false
    
    private let userDefaults = UserDefaults.standard
    private let fileManager = FileManager.default
    
    private init() {
        startNetworkMonitoring()
    }
    
    // MARK: - Network Monitoring
    private func startNetworkMonitoring() {
        // Simple network check
        Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            self?.checkNetworkStatus()
        }
    }
    
    private func checkNetworkStatus() {
        // Basic network check using URLSession
        let url = URL(string: "https://www.google.com")!
        var request = URLRequest(url: url)
        request.timeoutInterval = 2.0
        
        URLSession.shared.dataTask(with: request) { [weak self] _, response, error in
            DispatchQueue.main.async {
                if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                    self?.isOffline = false
                } else {
                    self?.isOffline = error != nil
                }
            }
        }.resume()
    }
    
    // MARK: - User Profile Cache
    func cacheUserProfile(_ user: User) {
        if let encoded = try? JSONEncoder().encode(user) {
            userDefaults.set(encoded, forKey: "cached_user_profile")
            print("✅ User profile cached")
        }
    }
    
    func getCachedUserProfile() -> User? {
        guard let data = userDefaults.data(forKey: "cached_user_profile"),
              let user = try? JSONDecoder().decode(User.self, from: data) else {
            return nil
        }
        return user
    }
    
    // MARK: - Conversations Cache
    func cacheConversations(_ conversations: [Conversation]) {
        if let encoded = try? JSONEncoder().encode(conversations) {
            userDefaults.set(encoded, forKey: "cached_conversations")
            print("✅ Conversations cached (\(conversations.count) items)")
        }
    }
    
    func getCachedConversations() -> [Conversation]? {
        guard let data = userDefaults.data(forKey: "cached_conversations"),
              let conversations = try? JSONDecoder().decode([Conversation].self, from: data) else {
            return nil
        }
        return conversations
    }
    
    // MARK: - Messages Cache
    func cacheMessages(_ messages: [Message], conversationId: UUID) {
        if let encoded = try? JSONEncoder().encode(messages) {
            userDefaults.set(encoded, forKey: "cached_messages_\(conversationId.uuidString)")
            print("✅ Messages cached (\(messages.count) items)")
        }
    }
    
    func getCachedMessages(conversationId: UUID) -> [Message]? {
        guard let data = userDefaults.data(forKey: "cached_messages_\(conversationId.uuidString)"),
              let messages = try? JSONDecoder().decode([Message].self, from: data) else {
            return nil
        }
        return messages
    }
    
    // MARK: - Emotion Logs Cache
    func cacheEmotionLogs(_ logs: [EmotionLog]) {
        if let encoded = try? JSONEncoder().encode(logs) {
            userDefaults.set(encoded, forKey: "cached_emotion_logs")
            print("✅ Emotion logs cached (\(logs.count) items)")
        }
    }
    
    func getCachedEmotionLogs() -> [EmotionLog]? {
        guard let data = userDefaults.data(forKey: "cached_emotion_logs"),
              let logs = try? JSONDecoder().decode([EmotionLog].self, from: data) else {
            return nil
        }
        return logs
    }
    
    // MARK: - Pending Messages Queue
    struct PendingMessage: Codable {
        let id: UUID
        let conversationId: UUID
        let content: String
        let timestamp: Date
    }
    
    func addPendingMessage(_ message: PendingMessage) {
        var pending = getPendingMessages()
        pending.append(message)
        
        if let encoded = try? JSONEncoder().encode(pending) {
            userDefaults.set(encoded, forKey: "pending_messages")
            print("✅ Pending message added to queue")
        }
    }
    
    func getPendingMessages() -> [PendingMessage] {
        guard let data = userDefaults.data(forKey: "pending_messages"),
              let messages = try? JSONDecoder().decode([PendingMessage].self, from: data) else {
            return []
        }
        return messages
    }
    
    func removePendingMessage(_ messageId: UUID) {
        var pending = getPendingMessages()
        pending.removeAll { $0.id == messageId }
        
        if let encoded = try? JSONEncoder().encode(pending) {
            userDefaults.set(encoded, forKey: "pending_messages")
            print("✅ Pending message removed from queue")
        }
    }
    
    func clearPendingMessages() {
        userDefaults.removeObject(forKey: "pending_messages")
        print("✅ Pending messages cleared")
    }
    
    // MARK: - Clear All Cache
    func clearAllCache() {
        let keys = [
            "cached_user_profile",
            "cached_conversations",
            "cached_emotion_logs",
            "pending_messages"
        ]
        
        keys.forEach { userDefaults.removeObject(forKey: $0) }
        print("✅ All cache cleared")
    }
    
    // MARK: - Cache Statistics
    func getCacheSize() -> String {
        let totalSize = userDefaults.dictionaryRepresentation()
            .filter { $0.key.starts(with: "cached_") }
            .reduce(0) { total, item in
                if let data = item.value as? Data {
                    return total + data.count
                }
                return total
            }
        
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(totalSize))
    }
}
