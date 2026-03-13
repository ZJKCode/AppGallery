//
//  LifeCycleView.swift
//  AppGallery
//
//  Created by jikuan zhang on 2026/3/4.
//

import Foundation
import SwiftUI

// 核心考点：View 的值类型特性、生命周期修饰符的使用场景。
struct LifeCycleView: View {
    @State private var count = 0
    
    var body: some View {
        Text("计数：\(count)")
            .onAppear {
                print("视图显示")
            }
            .onDisappear {
                print("视图消失")
            }.onChange(of: count) {newValue in
                print("计数变为：\(newValue)")
            }
            .task {
                // 异步任务（如网络请求）
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                count += 1
            }
    }
}

#Preview {
    LifeCycleView()
        .modelContainer(for: Item.self, inMemory: true)
}
