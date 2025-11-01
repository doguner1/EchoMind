//
//  ChatViewModel.swift
//  EchoMind
//
//  Created on 2025
//

import Foundation
import SwiftUI
import Supabase
import Combine

class ChatViewModel: ObservableObject {
    
    @Published var messages: [Message] = []
    @Published var inputText = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let database = DatabaseService.shared
    private let aiService = AIService.shared
    private let audioService = AudioService.shared
    private let cacheManager = CacheManager.shared
    private let hapticManager = HapticManager.shared
    
    var conversationId: UUID?
    var userId: UUID?
    
    // MARK: - Load Messages
    @MainActor
    func loadMessages() async {
        guard let conversationId = conversationId else { return }
        
        // Try to load from cache first
        if let cachedMessages = cacheManager.getCachedMessages(conversationId: conversationId) {
            messages = cachedMessages
            print("✅ Loaded \(cachedMessages.count) messages from cache")
        }
        
        // Then try to fetch from server
        do {
            let fetchedMessages = try await database.getMessages(conversationId: conversationId)
            messages = fetchedMessages
            
            // Update cache
            cacheManager.cacheMessages(fetchedMessages, conversationId: conversationId)
        } catch {
            print("❌ Error loading messages: \(error)")
            
            // If we have cached messages, use them
            if messages.isEmpty {
                errorMessage = "Mesajlar yüklenemedi"
            }
        }
    }
    
    // MARK: - Send Message
    @MainActor
    func sendMessage() async {
        guard !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        
        let userMessage = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        inputText = ""
        isLoading = true
        errorMessage = nil
        
        // Create conversation if needed
        if conversationId == nil {
            await createConversation()
        }
        
        guard let conversationId = conversationId else {
            errorMessage = "Konuşma oluşturulamadı"
            isLoading = false
            return
        }
        
        do {
            // Save user message
            let savedUserMessage = try await database.sendMessage(
                conversationId: conversationId,
                content: userMessage,
                senderType: "user"
            )
            
            messages.append(savedUserMessage)
            
            // Get AI response
            let chatMessages = messages.map { message in
                ChatMessage(
                    role: message.senderType == "user" ? "user" : "assistant",
                    content: message.content
                )
            }
            
            let aiResponse = try await aiService.getResponse(messages: chatMessages)
            
            // Create AI message
            let aiMessage = Message(
                id: UUID(),
                conversationId: conversationId,
                senderType: "assistant",
                content: aiResponse,
                audioUrl: nil,
                createdAt: Date()
            )
            
            messages.append(aiMessage)
            
            // Haptic feedback
            hapticManager.lightImpact()
            
        } catch {
            print("❌ Error sending message: \(error)")
            errorMessage = "Mesaj gönderilemedi"
        }
        
        isLoading = false
    }
    
    // MARK: - Create Conversation
    @MainActor
    private func createConversation() async {
        guard let userId = userId else { return }
        
        do {
            let conversation = try await database.createConversation(userId: userId)
            conversationId = conversation.id
            print("✅ Conversation created: \(conversation.id)")
        } catch {
            print("❌ Error creating conversation: \(error)")
        }
    }
    
    // MARK: - Send Voice Message
    @MainActor
    func sendVoiceMessage(audioURL: URL) async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Transcribe audio to text
            let transcribedText = try await audioService.transcribeAudio(url: audioURL)
            
            // Send as regular message
            inputText = transcribedText
            await sendMessage()
            
        } catch {
            print("❌ Error transcribing audio: \(error)")
            errorMessage = "Ses metne çevrilemedi"
        }
        
        isLoading = false
    }
    
    // MARK: - Clear Messages
    func clearMessages() {
        messages = []
        conversationId = nil
    }
}
