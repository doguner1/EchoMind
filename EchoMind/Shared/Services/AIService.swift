//
//  AIService.swift
//  EchoMind
//
//  Created on 2025
//

import Foundation

class AIService {
    
    static let shared = AIService()
    
    private let apiKey: String
    private let baseURL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash-exp:generateContent"
    
    private init() {
        self.apiKey = ConfigManager.geminiKey
    }
    
    // MARK: - System Prompt
    private let systemPrompt = """
    Sen EchoMind uygulamasının empatik yapay zeka terapistisin.
    Görevin kullanıcılara duygusal destek sağlamak, aktif dinleme yapmak ve profesyonel ama samimi bir dille rehberlik etmek.
    
    Kurallar:
    - Tıbbi teşhis koyma
    - Her zaman empatik ve yargılamadan cevapla
    - Kriz durumunda profesyonel yardım öner
    - Kısa ve anlaşılır cevaplar ver (max 3-4 cümle)
    - Kullanıcının duygularını yansıt ve doğrula
    """
    
    // MARK: - Get AI Response
    func getResponse(messages: [ChatMessage]) async throws -> String {
        // Kriz kontrolü
        if let lastMessage = messages.last, containsCrisisKeywords(lastMessage.content) {
            return Constants.CrisisKeywords.helplineMessage
        }
        
        // Gemini formatında mesajları hazırla
        var conversationText = systemPrompt + "\n\n"
        
        // Son 10 mesajı context olarak ekle
        let recentMessages = messages.suffix(Constants.OpenAI.maxContextMessages)
        for message in recentMessages {
            let role = message.role == "user" ? "Kullanıcı" : "Asistan"
            conversationText += "\(role): \(message.content)\n"
        }
        
        conversationText += "Asistan:"
        
        let requestBody: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": conversationText]
                    ]
                ]
            ],
            "generationConfig": [
                "temperature": Constants.OpenAI.temperature,
                "maxOutputTokens": Constants.OpenAI.maxTokens
            ]
        ]
        
        guard let url = URL(string: "\(baseURL)?key=\(apiKey)") else {
            throw AIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        request.timeoutInterval = Constants.API.timeout
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIError.networkError
        }
        
        guard httpResponse.statusCode == 200 else {
            print("❌ Gemini API Error: \(httpResponse.statusCode)")
            if let errorString = String(data: data, encoding: .utf8) {
                print("Error response: \(errorString)")
            }
            throw AIError.apiError(statusCode: httpResponse.statusCode)
        }
        
        let result = try JSONDecoder().decode(GeminiResponse.self, from: data)
        
        guard let content = result.candidates.first?.content.parts.first?.text else {
            throw AIError.noResponse
        }
        
        return content.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    // MARK: - Emotion Analysis
    func analyzeEmotion(text: String) async throws -> EmotionAnalysis {
        // Basit keyword-based emotion detection
        let lowercased = text.lowercased()
        
        // Pozitif kelimeler
        let positiveWords = ["mutlu", "iyi", "harika", "güzel", "sevindim", "memnun", "başarılı"]
        let positiveCount = positiveWords.filter { lowercased.contains($0) }.count
        
        // Negatif kelimeler
        let negativeWords = ["üzgün", "kötü", "mutsuz", "yorgun", "stresli", "kaygılı", "endişeli"]
        let negativeCount = negativeWords.filter { lowercased.contains($0) }.count
        
        // Kaygı kelimeleri
        let anxiousWords = ["kaygı", "endişe", "korku", "panik", "gergin"]
        let anxiousCount = anxiousWords.filter { lowercased.contains($0) }.count
        
        var emotion = "neutral"
        var intensity = 0.5
        
        if anxiousCount > 0 {
            emotion = "anxious"
            intensity = min(0.3 + Double(anxiousCount) * 0.2, 1.0)
        } else if positiveCount > negativeCount {
            emotion = "happy"
            intensity = min(0.5 + Double(positiveCount) * 0.15, 1.0)
        } else if negativeCount > positiveCount {
            emotion = "sad"
            intensity = min(0.5 + Double(negativeCount) * 0.15, 1.0)
        }
        
        return EmotionAnalysis(emotion: emotion, intensity: intensity)
    }
    
    // MARK: - Crisis Detection
    private func containsCrisisKeywords(_ text: String) -> Bool {
        let lowercased = text.lowercased()
        return Constants.CrisisKeywords.keywords.contains { lowercased.contains($0) }
    }
}

// MARK: - Models
struct ChatMessage {
    let role: String // "user" or "assistant"
    let content: String
}

struct EmotionAnalysis {
    let emotion: String
    let intensity: Double
}

// MARK: - Gemini Response Models
struct GeminiResponse: Codable {
    let candidates: [Candidate]
    
    struct Candidate: Codable {
        let content: Content
    }
    
    struct Content: Codable {
        let parts: [Part]
    }
    
    struct Part: Codable {
        let text: String
    }
}

// MARK: - Errors
enum AIError: Error {
    case invalidURL
    case networkError
    case apiError(statusCode: Int)
    case noResponse
    case decodingError
}
