//
//  DateExtensions.swift
//  ClearStudy
//
//  日期扩展工具
//

import Foundation

extension Date {
    // 获取当天的开始时间
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }
    
    // 获取当天的结束时间
    var endOfDay: Date {
        var components = DateComponents()
        components.day = 1
        components.second = -1
        return Calendar.current.date(byAdding: components, to: startOfDay) ?? self
    }
    
    // 获取本周的开始时间
    var startOfWeek: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: self)
        return calendar.date(from: components) ?? self
    }
    
    // 获取本周的结束时间
    var endOfWeek: Date {
        var components = DateComponents()
        components.day = 7
        components.second = -1
        return Calendar.current.date(byAdding: components, to: startOfWeek) ?? self
    }
    
    // 判断是否是同一天
    func isSameDay(as date: Date) -> Bool {
        Calendar.current.isDate(self, inSameDayAs: date)
    }
    
    // 判断是否是今天
    var isToday: Bool {
        isSameDay(as: Date())
    }
    
    // 格式化日期
    func formatted(as format: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        formatter.locale = Locale(identifier: "zh_Hans_CN")
        return formatter.string(from: self)
    }
    
    // 格式化为中文日期
    var formattedChinese: String {
        formatted(as: "yyyy年MM月dd日")
    }
    
    // 格式化为时间
    var formattedTime: String {
        formatted(as: "HH:mm")
    }
    
    // 格式化为星期
    var formattedWeekday: String {
        let weekdays = ["日", "一", "二", "三", "四", "五", "六"]
        let weekday = Calendar.current.component(.weekday, from: self)
        return "周\(weekdays[weekday - 1])"
    }
}

// MARK: - 时间段枚举
enum TimeSlot: Int, CaseIterable, Identifiable {
    case morning = 0   // 上午
    case afternoon = 1 // 下午
    case evening = 2    // 晚上
    
    var id: Int { rawValue }
    
    var displayName: String {
        switch self {
        case .morning: return "上午"
        case .afternoon: return "下午"
        case .evening: return "晚上"
        }
    }
    
    var icon: String {
        switch self {
        case .morning: return "sunrise"
        case .afternoon: return "sun.max"
        case .evening: return "moon.stars"
        }
    }
}
