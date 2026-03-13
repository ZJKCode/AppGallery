//
//  MVVMDemo.swift
//  AppGallery
//
//  Created by jikuan zhang on 2026/3/4.
//

import Foundation
import SwiftUI

//1. Model (数据模型)
struct User: Identifiable {
    let id = UUID()
    let name: String
    let age: Int
}

// 2.ViewModel (业务逻辑)
class UserViewModel : ObservableObject {
    // @Published 属性变化时自动通知View刷新
    @Published var users: [User] = []
    
    // 模拟网络请求加载数据
    func loadUsers() {
        DispatchQueue.main.asyncAfter(deadline: .now()) {
            self.users = [
                User(name: "张三", age: 20),
                User(name: "李四", age: 25)
            ]
        }
    }
}

// 3.View(UI 展示)
struct UserListView: View {
    @StateObject private var vm = UserViewModel()

    var body: some View {
        List(vm.users) { user in
            Text("\(user.name) - \(user.age)岁")
            
        }
        .onAppear {
            vm.loadUsers()
        }
    }
    
}

#Preview {
    UserListView()
        .modelContainer(for: Item.self, inMemory: true)
}
