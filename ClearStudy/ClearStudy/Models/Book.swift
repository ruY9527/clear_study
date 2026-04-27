//
//  Book.swift
//  ClearStudy
//
//  科目书籍数据模型 - 用于细分学习计划到书籍级别
//

import Foundation
import SwiftData
import SwiftUI

@Model
final class Book {
    @Attribute(.unique) var id: UUID
    var subjectId: UUID          // 所属科目ID
    var name: String             // 书籍名称
    var author: String           // 作者/出版社
    var totalPages: Int          // 总页数（可选）
    var estimatedHours: Double   // 预估学习时长（小时）
    var completedHours: Double   // 已完成时长（小时）
    var completedPages: Int      // 已完成页数
    var priorityRaw: Int         // 书籍优先级（存储原始值）
    var statusRaw: Int           // 学习状态（存储原始值）
    var reviewPhasesRaw: String  // 参与的复习轮次
    var isCustom: Bool           // 是否为自定义书籍
    var createdAt: Date          // 创建时间
    var order: Int               // 学习顺序
    
    // MARK: - 计算属性（Transient）
    @Transient
    var priority: BookPriority {
        get { BookPriority(rawValue: priorityRaw) ?? .normal }
        set { priorityRaw = newValue.rawValue }
    }
    
    @Transient
    var status: BookStatus {
        get { BookStatus(rawValue: statusRaw) ?? .notStarted }
        set { statusRaw = newValue.rawValue }
    }
    
    @Transient
    var reviewPhases: [ReviewPhase] {
        get {
            reviewPhasesRaw.split(separator: ",")
                .compactMap { ReviewPhase(rawValue: Int(String($0)) ?? 0) }
        }
        set {
            reviewPhasesRaw = newValue.map { String($0.rawValue) }.joined(separator: ",")
        }
    }
    
    @Transient
    var progress: Double {
        guard estimatedHours > 0 else { return 0 }
        return min(completedHours / estimatedHours, 1.0)
    }
    
    @Transient
    var pagesProgress: Double {
        guard totalPages > 0 else { return 0 }
        return min(Double(completedPages) / Double(totalPages), 1.0)
    }
    
    @Transient
    var remainingHours: Double {
        max(estimatedHours - completedHours, 0)
    }
    
    init(
        subjectId: UUID,
        name: String,
        author: String = "",
        totalPages: Int = 0,
        estimatedHours: Double = 20,
        priority: BookPriority = .normal,
        status: BookStatus = .notStarted,
        reviewPhases: [ReviewPhase] = ReviewPhase.allCases,
        isCustom: Bool = false,
        order: Int = 0
    ) {
        self.id = UUID()
        self.subjectId = subjectId
        self.name = name
        self.author = author
        self.totalPages = totalPages
        self.estimatedHours = estimatedHours
        self.completedHours = 0
        self.completedPages = 0
        self.priorityRaw = priority.rawValue
        self.statusRaw = status.rawValue
        self.reviewPhasesRaw = reviewPhases.map { String($0.rawValue) }.joined(separator: ",")
        self.isCustom = isCustom
        self.createdAt = Date()
        self.order = order
    }
}

// MARK: - 书籍优先级
enum BookPriority: Int, Codable, CaseIterable, Identifiable {
    case core = 1      // 核心重点
    case normal = 2    // 正常
    case reference = 3 // 参考资料
    
    var id: Int { rawValue }
    
    var displayName: String {
        switch self {
        case .core: return "核心重点"
        case .normal: return "正常"
        case .reference: return "参考资料"
        }
    }
    
    var weightCoefficient: Double {
        switch self {
        case .core: return 1.3
        case .normal: return 1.0
        case .reference: return 0.7
        }
    }
}

// MARK: - 书籍学习状态
enum BookStatus: Int, Codable, CaseIterable, Identifiable {
    case notStarted = 1  // 未开始
    case inProgress = 2  // 进行中
    case completed = 3   // 已完成
    case reviewing = 4   // 复习中
    
    var id: Int { rawValue }
    
    var displayName: String {
        switch self {
        case .notStarted: return "未开始"
        case .inProgress: return "进行中"
        case .completed: return "已完成"
        case .reviewing: return "复习中"
        }
    }
    
    var color: Color {
        switch self {
        case .notStarted: return .gray
        case .inProgress: return .blue
        case .completed: return .green
        case .reviewing: return .orange
        }
    }
}

// MARK: - Book扩展方法
extension Book {
    var formattedEstimatedTime: String {
        if estimatedHours >= 1 {
            return String(format: "%.0f小时", estimatedHours)
        }
        return String(format: "%.0f分钟", estimatedHours * 60)
    }
    
    var formattedCompletedTime: String {
        if completedHours >= 1 {
            return String(format: "%.1f小时", completedHours)
        }
        return String(format: "%.0f分钟", completedHours * 60)
    }
    
    var formattedRemainingTime: String {
        if remainingHours >= 1 {
            return String(format: "%.0f小时", remainingHours)
        }
        return String(format: "%.0f分钟", remainingHours * 60)
    }
    
    var progressText: String {
        String(format: "%.0f%%", progress * 100)
    }
}
