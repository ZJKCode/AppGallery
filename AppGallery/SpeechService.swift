//
//  SpeechService.swift
//  AppGallery
//
//  Created by jikuan zhang on 2026/3/12.
//

import Speech
import AVFoundation

final class SpeechService: NSObject {
    static let shared = SpeechService()
    private override init() {}
    
    let synthesizer = AVSpeechSynthesizer()
    let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "zh-CN"))
    private var task: SFSpeechRecognitionTask?
    
    // 语音转文字
    func requestPermission(completion: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { status in
            DispatchQueue.main.async {
                completion(status == .authorized)
            }
        }
    }
    
    func startRecording(result: @escaping (String?) -> Void) {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("rec.m4a")
        let req = SFSpeechAudioBufferRecognitionRequest()
        let engine = AVAudioEngine()
        let input = engine.inputNode
        
        let format = input.inputFormat(forBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            req.append(buffer)
        }
        
        engine.prepare()
        try? engine.start()
        
        task = recognizer?.recognitionTask(with: req) { res, err in
            if let res = res {
                result(res.bestTranscription.formattedString)
            }
            if err != nil || res?.isFinal == true {
                engine.stop()
                input.removeTap(onBus: 0)
            }
        }
    }
    
    func stopRecording() {
        task?.finish()
    }
    
    // 朗读
    func speak(_ text: String) {
        let utter = AVSpeechUtterance(string: text)
        utter.voice = AVSpeechSynthesisVoice(language: "zh-CN")
        synthesizer.speak(utter)
    }
    
    func stopSpeak() {
        synthesizer.stopSpeaking(at: .immediate)
    }
}
