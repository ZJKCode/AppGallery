//
//  ChatView.swift
//  AppGallery
//
//  Created by jikuan zhang on 2026/3/12.
//

import SwiftUI

struct ChatView: View {
    @StateObject private var vm = ChatViewModel()
    @State private var inputText = ""
    @State private var useRAG = true
    @State private var isRecording = false
    
    private let speech = SpeechService.shared
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    List($vm.messages) { $msg in
                        ChatBubble(message: msg)
                            .listRowSeparator(.hidden)
                            .listRowInsets(.init(top: 6, leading: 12, bottom: 6, trailing: 12))
                            .id(msg.id)
                    }
                    .listStyle(.plain)
                    .onChange(of: vm.messages.count) { _ in
                        if let last = vm.messages.last {
                            withAnimation {
                                proxy.scrollTo(last.id, anchor: .bottom)
                            }
                        }
                    }
                }
                
                if let error = vm.error {
                    HStack {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.caption)
                        Button("重试") { vm.retryLast() }
                            .font(.caption)
                    }
                    .padding(.vertical, 4)
                }
                
                VStack(spacing: 0) {
                    Toggle("使用知识库问答", isOn: $useRAG)
                        .padding(.horizontal, 16)
                    
                    HStack(spacing: 10) {
                        Button(action: toggleRecord) {
                            Image(systemName: isRecording ? "mic.fill" : "mic")
                                .foregroundColor(isRecording ? .red : .blue)
                        }
                        
                        TextField("输入消息...", text: $inputText)
                            .textFieldStyle(.roundedBorder)
                        
                        if vm.isLoading {
                            ProgressView()
                                .frame(width: 44, height: 44)
                        } else {
                            Button(action: sendMessage) {
                                Image(systemName: "paperplane.fill")
                                    .font(.title)
                            }
                            .disabled(inputText.isEmpty)
                        }
                    }
                    .padding(12)
                }
                .background(.ultraThinMaterial)
            }
            .navigationTitle("AI 智能助手")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("清空") { vm.clearHistory() }
                }
            }
        }
    }
    
    private func sendMessage() {
        guard !inputText.isEmpty else { return }
        let text = inputText
        inputText = ""
        vm.sendMessage(text: text, useRAG: useRAG)
    }
    
    private func toggleRecord() {
        if isRecording {
            speech.stopRecording()
            isRecording = false
        } else {
            speech.requestPermission { ok in
                if ok {
                    isRecording = true
                    speech.startRecording { text in
                        DispatchQueue.main.async {
                            inputText = text ?? ""
                            isRecording = false
                        }
                    }
                }
            }
        }
    }
}

struct ChatBubble: View {
    let message: ChatMessage
    
    var body: some View {
        HStack(alignment: .bottom) {
            if message.role == .user { Spacer() }
            
            Text(message.content.isEmpty ? "思考中..." : message.content)
                .padding(12)
                .foregroundColor(message.role == .user ? .white : .black)
                .background(
                    message.role == .user
                    ? Color.blue.cornerRadius(16)
                    : Color(.systemGray5).cornerRadius(16)
                )
            
            if message.role == .assistant { Spacer() }
        }
    }
}

struct ChatView_Previews: PreviewProvider {
    static var previews: some View {
        ChatView()
    }
}
