//
//  LLMStreamService.swift
//  AppGallery
//
//  Created by jikuan zhang on 2026/3/12.
//

import Foundation

final class LLMStreamService {
    static let shared = LLMStreamService()
    private init() {}
    
    // MARK: - 豆包API配置（替换成你的）
    private let baseURL = URL(string: "https://ark.cn-beijing.volces.com/api/v3/chat/completions")!
    private let apiKey = "6a0060be-15ba-44c8-8df9-4c5d0b906427" // 替换成真实API Key
    private let model = "doubao-seed-2-0-lite-260215" // 豆包模型名（根据申请的调整）
    private let maxRetries = 2
    private let timeout: TimeInterval = 30

    // MARK: - 豆包流式对话（适配豆包API格式）
    func sendStream(
        messages: [ChatMessage],
        useRAG: Bool = false,
        retryCount: Int = 0,
        onChunk: @escaping (String) -> Void,
        onComplete: @escaping (Error?) -> Void
    ) {
        // 豆包API的消息格式（和OpenAI一致，但需确认）
        var reqMessages = messages.map { [
            "role": $0.role.rawValue,
            "content": $0.content
        ]}
        
        // 豆包API请求体（核心适配）
        var body: [String: Any] = [
            "model": model,
            "stream": true, // 开启流式
            "messages": reqMessages,
            "temperature": 0.7, // 豆包参数
            "max_tokens": 2000,
            "use_rag": useRAG // 如需RAG，后端需对接豆包知识库
        ]
        
        var request = URLRequest(url: baseURL, timeoutInterval: timeout)
        request.httpMethod = "POST"
        // 豆包API的鉴权头（以平台提供的为准，常见两种）
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        // 如需要AK/SK鉴权，替换上面的头：
        // request.setValue(accessKeyId, forHTTPHeaderField: "X-Volc-AccessKey")
        // request.setValue(signature, forHTTPHeaderField: "X-Volc-Signature")
        
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("zh-CN", forHTTPHeaderField: "Accept-Language")
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        } catch {
            onComplete(error)
            return
        }
        
        // 发起请求 + 弱网重试
        let task = URLSession.shared.dataTask(with: request) { [weak self] data, resp, error in
            guard let self = self else { return }
            
            // 错误处理 + 指数退避重试
            if let error = error {
                if retryCount < self.maxRetries {
                    let delay = pow(2.0, Double(retryCount)) // 1s→2s→4s
                    DispatchQueue.global().asyncAfter(deadline: .now() + delay) {
                        self.sendStream(
                            messages: messages,
                            useRAG: useRAG,
                            retryCount: retryCount + 1,
                            onChunk: onChunk,
                            onComplete: onComplete
                        )
                    }
                    return
                }
                onComplete(error)
                return
            }
            
            // 解析豆包流式响应（和OpenAI SSE格式一致，仅字段校验）
            guard let data = data, let str = String(data: data, encoding: .utf8) else {
                onComplete(NSError(domain: "DoubaoAPI", code: -1, userInfo: [NSLocalizedDescriptionKey: "响应解析失败"]))
                return
            }
            
            let lines = str.components(separatedBy: "\n")
            for line in lines {
                guard line.hasPrefix("data: "), line != "data: [DONE]" else { continue }
                let jsonStr = line.dropFirst(6)
                guard let jsonData = jsonStr.data(using: .utf8) else { continue }
                
                do {
                    if let obj = try JSONSerialization.jsonObject(with: jsonData) as? [String: Any],
                       let choices = obj["choices"] as? [[String: Any]],
                       let delta = choices.first?["delta"] as? [String: Any],
                       let content = delta["content"] as? String,
                       !content.isEmpty {
                        // 逐字回调给UI
                        DispatchQueue.main.async {
                            onChunk(content)
                        }
                    }
                } catch {
                    continue // 单条解析失败不影响整体
                }
            }
            
            // 流式结束
            DispatchQueue.main.async {
                onComplete(nil)
            }
        }
        task.resume()
    }
}

