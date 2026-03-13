//
//  NavigationDemo.swift
//  AppGallery
//
//  Created by jikuan zhang on 2026/3/4.
//

import Foundation
import SwiftUI
struct NavigationDemo : View {
    var body: some View {
        NavigationStack {
            List(1...10, id: \.self) { index in
                           // 导航链接（跳转到详情页）
                           NavigationLink("第\(index)页") {
                               DetailView(num: index)
                           }
                       }
                       .navigationTitle("导航示例") // 导航栏标题
                       .navigationBarTitleDisplayMode(.large) // 标题样式
        }
    }
}

struct DetailView : View {
    let num: Int
    var body: some View {
        Text("详情\(num)")
            .navigationTitle("详情")
    }
}


#Preview {
    NavigationDemo()
        .modelContainer(for: Item.self, inMemory: true)
}
