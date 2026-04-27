//
//  GlobalSettings.swift
//  ClearStudy
//
//  全局备考属性模型 - 全科目通用参数
//

import Foundation
import SwiftUI

// MARK: - 备考类型
enum PreparationType: String, Codable, CaseIterable, Identifiable {
    case fullTime = "全职备考"      // 每日8-10小时
    case partTime = "在职备考"      // 每日2-4小时
    case atSchool = "在校备考"      // 每日4-6小时
    
    var id: String { rawValue }
    
    var dailyHoursRange: ClosedRange<Double> {
        switch self {
        case .fullTime: return 8...10
        case .partTime: return 2...4
        case .atSchool: return 4...6
        }
    }
    
    var recommendedDailyHours: Double {
        switch self {
        case .fullTime: return 8
        case .partTime: return 3
        case .atSchool: return 5
        }
    }
    
    var description: String {
        switch self {
        case .fullTime: return "每日可学时长 8-10 小时"
        case .partTime: return "每日可学时长 2-4 小时"
        case .atSchool: return "每日可学时长 4-6 小时"
        }
    }
}

// MARK: - 可学习时间段
enum StudyTimeSlot: String, Codable, CaseIterable, Identifiable {
    case morning = "早段"    // 6:00-12:00
    case afternoon = "午段"  // 12:00-18:00
    case evening = "晚段"    // 18:00-24:00
    
    var id: String { rawValue }
    
    var timeRange: String {
        switch self {
        case .morning: return "6:00-12:00"
        case .afternoon: return "12:00-18:00"
        case .evening: return "18:00-24:00"
        }
    }
    
    var icon: String {
        switch self {
        case .morning: return "sunrise.fill"
        case .afternoon: return "sun.max.fill"
        case .evening: return "moon.stars.fill"
        }
    }
}

// MARK: - 周学习规则
enum WeeklyStudyRule: String, Codable, CaseIterable, Identifiable {
    case allWeek = "全周学习"
    case singleRest = "单休（周日休息）"
    case doubleRest = "双休（周六+周日休息）"
    case custom = "自定义休息日"
    
    var id: String { rawValue }
    
    var correctionFactor: Double {
        switch self {
        case .allWeek: return 1.0
        case .singleRest: return 0.86   // 6/7
        case .doubleRest: return 0.71   // 5/7
        case .custom: return 1.0        // 需要用户自定义计算
        }
    }
    
    var description: String {
        switch self {
        case .allWeek: return "每天坚持学习"
        case .singleRest: return "周日放松休息"
        case .doubleRest: return "周末双休放松"
        case .custom: return "自定义休息安排"
        }
    }
}

// MARK: - 全局备考属性（使用AppStorage存储）
class GlobalSettings: ObservableObject {
    // 是否已完成首次配置
    @AppStorage("hasCompletedSetup") var hasCompletedSetup: Bool = false {
        willSet { objectWillChange.send() }
    }

    // 备考类型
    @AppStorage("preparationType") var preparationTypeRaw: String = PreparationType.atSchool.rawValue {
        willSet { objectWillChange.send() }
    }
    var preparationType: PreparationType {
        get { PreparationType(rawValue: preparationTypeRaw) ?? .atSchool }
        set {
            preparationTypeRaw = newValue.rawValue
        }
    }

    // 每日可投入总学习时长（小时）
    @AppStorage("dailyTotalHours") var dailyTotalHours: Double = 5.0 {
        willSet { objectWillChange.send() }
    }

    // 备考周期开始日期
    @AppStorage("startDate") var startDate: Date = Date() {
        willSet { objectWillChange.send() }
    }

    // 考研初试截止日期（默认当年12月第三个周六）
    @AppStorage("examDate") var examDate: Date = defaultExamDate {
        willSet { objectWillChange.send() }
    }

    // 可学习时间段（存储为逗号分隔的字符串）
    @AppStorage("availableTimeSlots") var availableTimeSlotsRaw: String = StudyTimeSlot.allCases.map { $0.rawValue }.joined(separator: ",") {
        willSet { objectWillChange.send() }
    }
    var availableTimeSlots: [StudyTimeSlot] {
        get {
            availableTimeSlotsRaw.split(separator: ",")
                .compactMap { StudyTimeSlot(rawValue: String($0)) }
        }
        set {
            availableTimeSlotsRaw = newValue.map { $0.rawValue }.joined(separator: ",")
        }
    }

    // 周学习规则
    @AppStorage("weeklyStudyRule") var weeklyStudyRuleRaw: String = WeeklyStudyRule.allWeek.rawValue {
        willSet { objectWillChange.send() }
    }
    var weeklyStudyRule: WeeklyStudyRule {
        get { WeeklyStudyRule(rawValue: weeklyStudyRuleRaw) ?? .allWeek }
        set {
            weeklyStudyRuleRaw = newValue.rawValue
        }
    }

    // 自定义休息日（存储为逗号分隔的数字，1=周日，2=周一...7=周六）
    @AppStorage("customRestDays") var customRestDaysRaw: String = "" {
        willSet { objectWillChange.send() }
    }
    var customRestDays: [Int] {
        get { customRestDaysRaw.split(separator: ",").compactMap { Int(String($0)) } }
        set {
            customRestDaysRaw = newValue.map { String($0) }.joined(separator: ",")
        }
    }
    
    // MARK: - 计算属性
    
    // 总可用复习天数
    var totalStudyDays: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: startDate, to: examDate)
        return max(components.day ?? 0, 0)
    }
    
    // 总可用学习时长池（小时）
    var totalStudyHoursPool: Double {
        dailyTotalHours * Double(totalStudyDays) * weeklyStudyRule.correctionFactor
    }
    
    // 考研倒计时天数
    var daysUntilExam: Int {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: examDate))
        return max(components.day ?? 0, 0)
    }
    
    // 是否是短期备考（不足1个月）
    var isShortTermPreparation: Bool {
        daysUntilExam < 30
    }
    
    // 默认考研日期计算
    private static var defaultExamDate: Date {
        let currentYear = Calendar.current.component(.year, from: Date())
        // 当年12月第三个周六
        let december = DateComponents(year: currentYear, month: 12, day: 1)
        let firstDay = Calendar.current.date(from: december) ?? Date()
        
        // 找到12月第一个周六
        var firstSaturday = firstDay
        while Calendar.current.component(.weekday, from: firstSaturday) != 7 {
            firstSaturday = Calendar.current.date(byAdding: .day, value: 1, to: firstSaturday) ?? firstDay
        }
        
        // 第三个周六 = 第一个周六 + 14天
        return Calendar.current.date(byAdding: .day, value: 14, to: firstSaturday) ?? firstDay
    }
    
    // MARK: - 轮次划分日期
    
    // 基础轮结束日期（考前6个月）
    var foundationPhaseEndDate: Date {
        Calendar.current.date(byAdding: .month, value: -6, to: examDate) ?? examDate
    }
    
    // 强化轮结束日期（考前2个月）
    var reinforcementPhaseEndDate: Date {
        Calendar.current.date(byAdding: .month, value: -2, to: examDate) ?? examDate
    }
    
    // 各轮次天数计算
    var foundationDays: Int {
        let calendar = Calendar.current
        let end = min(foundationPhaseEndDate, examDate)
        let components = calendar.dateComponents([.day], from: startDate, to: end)
        return max(components.day ?? 0, 0)
    }
    
    var reinforcementDays: Int {
        let calendar = Calendar.current
        let start = foundationPhaseEndDate
        let end = reinforcementPhaseEndDate
        if start >= end { return 0 }
        let components = calendar.dateComponents([.day], from: start, to: end)
        return max(components.day ?? 0, 0)
    }
    
    var sprintDays: Int {
        let calendar = Calendar.current
        let start = reinforcementPhaseEndDate
        if start >= examDate { return 0 }
        let components = calendar.dateComponents([.day], from: start, to: examDate)
        return max(components.day ?? 0, 0)
    }
    
    // MARK: - 方法
    
    func updatePreparationType(_ type: PreparationType) {
        preparationTypeRaw = type.rawValue
        // 自动更新推荐时长
        dailyTotalHours = type.recommendedDailyHours
    }
    
    func reset() {
        hasCompletedSetup = false
        preparationTypeRaw = PreparationType.atSchool.rawValue
        dailyTotalHours = 5.0
        startDate = Date()
        examDate = GlobalSettings.defaultExamDate
        availableTimeSlotsRaw = StudyTimeSlot.allCases.map { $0.rawValue }.joined(separator: ",")
        weeklyStudyRuleRaw = WeeklyStudyRule.allWeek.rawValue
        customRestDaysRaw = ""
    }
}