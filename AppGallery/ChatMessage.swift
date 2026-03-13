//
//  ChatMessage.swift
//  AppGallery
//
//  Created by jikuan zhang on 2026/3/12.
//

import Foundation

struct ChatMessage: Identifiable, Codable {
    enum Role: String, Codable {
        case system, user, assistant
    }
    let id = UUID()
    let role: Role
    var content: String
    let createTime = Date()
    var isRAGAnswer = false
    var isComplete = true
}
