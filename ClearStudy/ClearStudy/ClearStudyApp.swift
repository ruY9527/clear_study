//
//  ClearStudyApp.swift
//  ClearStudy
//
//  iOS考研科目时间规划App
//

import SwiftUI
import SwiftData

@main
struct ClearStudyApp: App {
    let container: ModelContainer

    init() {
        do {
            // 创建模型容器，包含科目、计划、书籍三种模型
            let config = ModelConfiguration(isStoredInMemoryOnly: false, allowsSave: true)
            container = try ModelContainer(
                for: Subject.self, StudyPlan.self, Book.self,
                configurations: config
            )
        } catch {
            // 如果初始化失败，尝试删除旧数据重新创建
            do {
                // 使用内存模式作为后备
                let config = ModelConfiguration(isStoredInMemoryOnly: true)
                container = try ModelContainer(
                    for: Subject.self, StudyPlan.self, Book.self,
                    configurations: config
                )
                print("Warning: Using in-memory storage due to initialization failure: \(error)")
            } catch {
                fatalError("Failed to initialize ModelContainer even with in-memory mode: \(error)")
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(container)
    }
}
