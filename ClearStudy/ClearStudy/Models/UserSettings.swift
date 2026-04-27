//
//  UserSettings.swift
//  ClearStudy
//
//  用户设置模型
//

import Foundation
import SwiftUI

// MARK: - 用户设置（使用AppStorage存储）
class UserSettings: ObservableObject {
    // 考研日期设置
    @AppStorage("examDate") var examDate: Date = defaultExamDate
    
    private static var defaultExamDate: Date {
        var components = DateComponents()
        components.year = Calendar.current.component(.year, from: Date()) + 1
        components.month = 12
        components.day = 25
        return Calendar.current.date(from: components) ?? Date()
    }
    
    // 每日学习总时长（分钟）
    @AppStorage("dailyStudyMinutes") var dailyStudyMinutes: Int = 480 // 默认8小时
    
    // 学习时段设置
    @AppStorage("morningStartHour") var morningStartHour: Int = 8
    @AppStorage("morningEndHour") var morningEndHour: Int = 12
    @AppStorage("afternoonStartHour") var afternoonStartHour: Int = 14
    @AppStorage("afternoonEndHour") var afternoonEndHour: Int = 18
    @AppStorage("eveningStartHour") var eveningStartHour: Int = 19
    @AppStorage("eveningEndHour") var eveningEndHour: Int = 22
    
    // 提醒设置
    @AppStorage("reminderEnabled") var reminderEnabled: Bool = true
    @AppStorage("reminderMinutesBefore") var reminderMinutesBefore: Int = 15
    
    // 显示模式
    @AppStorage("isDarkMode") var isDarkMode: Bool = false
    
    // 总学习时长（秒）
    @AppStorage("totalStudyTime") var totalStudyTime: TimeInterval = 0
    
    // 计算考研倒计时
    var daysUntilExam: Int {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: examDate))
        return max(components.day ?? 0, 0)
    }
    
    // 格式化总学习时长
    var formattedTotalStudyTime: String {
        let hours = Int(totalStudyTime) / 3600
        let minutes = (Int(totalStudyTime) % 3600) / 60
        if hours > 0 {
            return "\(hours)小时\(minutes)分钟"
        }
        return "\(minutes)分钟"
    }
    
    // 每日学习时长（格式化）
    var formattedDailyStudyTime: String {
        let hours = dailyStudyMinutes / 60
        let minutes = dailyStudyMinutes % 60
        if hours > 0 && minutes > 0 {
            return "\(hours)小时\(minutes)分钟"
        } else if hours > 0 {
            return "\(hours)小时"
        }
        return "\(minutes)分钟"
    }
}