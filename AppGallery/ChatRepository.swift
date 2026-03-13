//
//  ChatRepository.swift
//  AppGallery
//
//  Created by jikuan zhang on 2026/3/12.
//

import Foundation

final class ChatRepository {
    static let shared = ChatRepository()
    private init() {}
    
    private let llm = LLMStreamService.shared
    private let maxHistoryCount = 15
    
    func trimMessages(_ messages: [ChatMessage]) -> [ChatMessage] {
        guard messages.count > maxHistoryCount else { return messages }
        return Array(messages.suffix(maxHistoryCount))
    }
    
    func chatStream(
        messages: [ChatMessage],
        useRAG: Bool,
        onChunk: @escaping (String) -> Void,
        onComplete: @escaping (Error?) -> Void
    ) {
        let trimmed = trimMessages(messages)
        llm.sendStream(messages: trimmed, useRAG: useRAG, onChunk: onChunk, onComplete: onComplete)
    }
}
