//
//  ConfigManager.swift
//  EchoMind
//
//  Created on 2025
//

import Foundation

enum ConfigManager {
    
    // MARK: - Config Keys
    private enum Keys {
        static let supabaseURL = "SUPABASE_URL"
        static let supabaseAnonKey = "SUPABASE_ANON_KEY"
        static let openAIKey = "OPENAI_API_KEY"
        static let geminiKey = "GEMINI_API_KEY"
    }
    
    // MARK: - Get Config Value
    private static func getValue(forKey key: String) -> String {
        guard let path = Bundle.main.path(forResource: "Config", ofType: "plist"),
              let config = NSDictionary(contentsOfFile: path),
              let value = config[key] as? String else {
            fatalError("❌ Config.plist'te \(key) bulunamadı!")
        }
        return value
    }
    
    // MARK: - Public API
    static var supabaseURL: String {
        getValue(forKey: Keys.supabaseURL)
    }
    
    static var supabaseAnonKey: String {
        getValue(forKey: Keys.supabaseAnonKey)
    }
    
    static var openAIKey: String {
        getValue(forKey: Keys.openAIKey)
    }
    
    static var geminiKey: String {
        getValue(forKey: Keys.geminiKey)
    }
}
