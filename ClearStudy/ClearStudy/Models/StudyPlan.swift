//
//  StudyPlan.swift
//  ClearStudy
//
//  学习计划数据模型 - SwiftData兼容版本
//

import Foundation
import SwiftData

@Model
final class StudyPlan {
    @Attribute(.unique) var id: UUID
    var subjectId: UUID         // 关联科目ID
    var studyDate: Date         // 学习日期
    var startTime: Date         // 开始时间
    var endTime: Date           // 结束时间
    var isCompleted: Bool       // 完成状态
    var duration: TimeInterval  // 计划时长（秒）
    var createdAt: Date         // 创建时间
    var planTypeRaw: Int        // 计划维度（存储原始值）
    
    // MARK: - 计算属性（Transient）
    @Transient
    var planType: PlanType {
        get { PlanType(rawValue: planTypeRaw) ?? .daily }
        set { planTypeRaw = newValue.rawValue }
    }
    
    init(
        subjectId: UUID,
        studyDate: Date,
        startTime: Date,
        endTime: Date,
        planType: PlanType = .daily,
        isCompleted: Bool = false
    ) {
        self.id = UUID()
        self.subjectId = subjectId
        self.studyDate = studyDate
        self.startTime = startTime
        self.endTime = endTime
        self.isCompleted = isCompleted
        self.duration = endTime.timeIntervalSince(startTime)
        self.createdAt = Date()
        self.planTypeRaw = planType.rawValue
    }
}

// MARK: - 计划类型枚举
enum PlanType: Int, Codable, CaseIterable, Identifiable {
    case daily = 1
    case weekly = 2
    case phase = 3
    
    var id: Int { rawValue }
    
    var displayName: String {
        switch self {
        case .daily: return "每日计划"
        case .weekly: return "每周计划"
        case .phase: return "阶段性计划"
        }
    }
}

// MARK: - 学习计划扩展方法
extension StudyPlan {
    var formattedDuration: String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        if hours > 0 {
            return "\(hours)小时\(minutes)分钟"
        }
        return "\(minutes)分钟"
    }
    
    var formattedTimeRange: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return "\(formatter.string(from: startTime)) - \(formatter.string(from: endTime))"
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月dd日"
        return formatter.string(from: studyDate)
    }
}
