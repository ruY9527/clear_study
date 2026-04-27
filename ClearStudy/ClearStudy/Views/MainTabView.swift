//
//  MainTabView.swift
//  ClearStudy
//
//  主标签视图 - 首次启动检测
//

import SwiftUI
import SwiftData

struct MainTabView: View {
    @StateObject private var globalSettings = GlobalSettings()
    @StateObject private var userSettings = UserSettings()

    var body: some View {
        Group {
            if !globalSettings.hasCompletedSetup {
                OnboardingView(globalSettings: globalSettings)
            } else {
                mainTabContent
            }
        }
    }

    private var mainTabContent: some View {
        TabView {
            SubjectManagementView()
                .tabItem {
                    Label("科目管理", systemImage: "books.vertical")
                }

            TimePlanningView()
                .tabItem {
                    Label("时间规划", systemImage: "calendar.badge.clock")
                }

            ProgressStatisticsView()
                .tabItem {
                    Label("进度统计", systemImage: "chart.bar.xaxis")
                }

            SettingsView()
                .tabItem {
                    Label("个人设置", systemImage: "person.circle")
                }
        }
        .tint(.blue)
        .environmentObject(globalSettings)
        .environmentObject(userSettings)
    }
}

#Preview {
    MainTabView()
        .modelContainer(for: [Subject.self, StudyPlan.self], inMemory: true)
}