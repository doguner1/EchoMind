//
//  CacheManagerTests.swift
//  EchoMindTests
//
//  Created on 2025
//

import XCTest
@testable import EchoMind

final class CacheManagerTests: XCTestCase {
    
    var cacheManager: CacheManager!
    
    override func setUp() {
        super.setUp()
        cacheManager = CacheManager.shared
        cacheManager.clearAllCache()
    }
    
    override func tearDown() {
        cacheManager.clearAllCache()
        cacheManager = nil
        super.tearDown()
    }
    
    // MARK: - Pending Messages Tests
    func testAddPendingMessage() {
        let message = CacheManager.PendingMessage(
            id: UUID(),
            conversationId: UUID(),
            content: "Test message",
            timestamp: Date()
        )
        
        cacheManager.addPendingMessage(message)
        let pending = cacheManager.getPendingMessages()
        
        XCTAssertEqual(pending.count, 1)
        XCTAssertEqual(pending.first?.content, "Test message")
    }
    
    func testRemovePendingMessage() {
        let messageId = UUID()
        let message = CacheManager.PendingMessage(
            id: messageId,
            conversationId: UUID(),
            content: "Test message",
            timestamp: Date()
        )
        
        cacheManager.addPendingMessage(message)
        XCTAssertEqual(cacheManager.getPendingMessages().count, 1)
        
        cacheManager.removePendingMessage(messageId)
        XCTAssertEqual(cacheManager.getPendingMessages().count, 0)
    }
    
    func testClearPendingMessages() {
        let message1 = CacheManager.PendingMessage(
            id: UUID(),
            conversationId: UUID(),
            content: "Message 1",
            timestamp: Date()
        )
        let message2 = CacheManager.PendingMessage(
            id: UUID(),
            conversationId: UUID(),
            content: "Message 2",
            timestamp: Date()
        )
        
        cacheManager.addPendingMessage(message1)
        cacheManager.addPendingMessage(message2)
        XCTAssertEqual(cacheManager.getPendingMessages().count, 2)
        
        cacheManager.clearPendingMessages()
        XCTAssertEqual(cacheManager.getPendingMessages().count, 0)
    }
}
