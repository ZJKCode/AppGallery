//
//  ChatViewModel.swift
//  AppGallery
//
//  Created by jikuan zhang on 2026/3/12.
//
import SwiftUI
import Combine

class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var isLoading = false
    @Published var error: String?
    
    private let repo = ChatRepository.shared
    private var currentAnswer = ""
    
    func sendMessage(text: String, useRAG: Bool = false) {
        let userMsg = ChatMessage(role: .user, content: text)
        messages.append(userMsg)
        
        let botMsg = ChatMessage(role: .assistant, content: "", isComplete: false)
        messages.append(botMsg)
        
        isLoading = true
        error = nil
        currentAnswer = ""
        
        repo.chatStream(messages: messages.dropLast(), useRAG: useRAG) { [weak self] chunk in
            guard let self = self else { return }
            self.currentAnswer += chunk
            DispatchQueue.main.async {
                // 安全修改最后一条助手消息的内容
                if self.messages.last?.role == .assistant {
                    self.messages[self.messages.count - 1].content = self.currentAnswer
                }
            }
        } onComplete: { [weak self] error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoading = false
                
                if let error = error {
                    self.error = "网络异常，点击重试"
                } else {
                    // 修复核心：先判断数组非空 + 最后一条是助手消息，再修改isComplete
                    if !self.messages.isEmpty, self.messages.last?.role == .assistant {
                        self.messages[self.messages.count - 1].isComplete = true
                    }
                }
            }
        }
    }
    
    func retryLast() {
        guard let lastUserMsg = messages.last(where: { $0.role == .user }) else { return }
        // 移除最后一条用户消息 + 未完成的助手消息
        messages.removeAll { $0.id == lastUserMsg.id || ($0.role == .assistant && !$0.isComplete) }
        sendMessage(text: lastUserMsg.content, useRAG: true)
    }
    
    func clearHistory() {
        messages.removeAll()
    }
}
