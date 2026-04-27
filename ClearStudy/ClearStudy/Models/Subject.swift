//
//  Subject.swift
//  ClearStudy
//
//  考研科目数据模型 - SwiftData兼容版本
//

import Foundation
import SwiftData

@Model
final class Subject {
    @Attribute(.unique) var id: UUID
    var code: String                 // 科目代码
    var name: String                 // 科目名称
    var difficultyRaw: Int           // 备考难度（存储原始值）
    var note: String                 // 备注信息
    var createdAt: Date              // 创建时间
    var isPinned: Bool               // 是否置顶
    var totalStudyTime: TimeInterval // 累计学习时长（秒）
    
    // MARK: - 智能规划属性
    var fullScore: Double            // 科目满分分值
    var baseLevelRaw: Int            // 个人基础水平（存储原始值）
    var priorityRaw: Int             // 科目优先级（存储原始值）
    var reviewPhasesRaw: String      // 复习轮次要求（存储为逗号分隔的数字）
    
    // 智能规划结果
    var totalPlannedHours: Double    // 总分配时长（小时）
    var foundationHours: Double      // 基础轮时长
    var reinforcementHours: Double   // 强化轮时长
    var sprintHours: Double          // 冲刺轮时长
    var dailyRecommendedMinutes: Int // 每日推荐学习分钟数
    
    // MARK: - 计算属性（Transient，不存储）
    @Transient
    var difficulty: Difficulty {
        get { Difficulty(rawValue: difficultyRaw) ?? .medium }
        set { difficultyRaw = newValue.rawValue }
    }
    
    @Transient
    var baseLevel: BaseLevel {
        get { BaseLevel(rawValue: baseLevelRaw) ?? .someFoundation }
        set { baseLevelRaw = newValue.rawValue }
    }
    
    @Transient
    var priority: SubjectPriority {
        get { SubjectPriority(rawValue: priorityRaw) ?? .core }
        set { priorityRaw = newValue.rawValue }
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
    var category: SubjectCategory {
        SubjectCategory.fromCode(code: code)
    }
    
    init(
        code: String,
        name: String,
        difficulty: Difficulty = .medium,
        note: String = "",
        isPinned: Bool = false,
        fullScore: Double = 100,
        baseLevel: BaseLevel = .someFoundation,
        priority: SubjectPriority = .core,
        reviewPhases: [ReviewPhase] = ReviewPhase.allCases
    ) {
        self.id = UUID()
        self.code = code
        self.name = name
        self.difficultyRaw = difficulty.rawValue
        self.note = note
        self.createdAt = Date()
        self.isPinned = isPinned
        self.totalStudyTime = 0
        
        self.fullScore = fullScore
        self.baseLevelRaw = baseLevel.rawValue
        self.priorityRaw = priority.rawValue
        self.reviewPhasesRaw = reviewPhases.map { String($0.rawValue) }.joined(separator: ",")
        
        self.totalPlannedHours = 0
        self.foundationHours = 0
        self.reinforcementHours = 0
        self.sprintHours = 0
        self.dailyRecommendedMinutes = 0
    }
}

// MARK: - 备考难度枚举
enum Difficulty: Int, Codable, CaseIterable, Identifiable {
    case easy = 1
    case medium = 2
    case hard = 3
    
    var id: Int { rawValue }
    
    var displayName: String {
        switch self {
        case .easy: return "简单"
        case .medium: return "中等"
        case .hard: return "困难"
        }
    }
    
    var weightCoefficient: Double {
        switch self {
        case .easy: return 0.8
        case .medium: return 1.0
        case .hard: return 1.3
        }
    }
}

// MARK: - 个人基础水平枚举
enum BaseLevel: Int, Codable, CaseIterable, Identifiable {
    case zero = 1
    case someFoundation = 2
    case proficient = 3
    
    var id: Int { rawValue }
    
    var displayName: String {
        switch self {
        case .zero: return "零基础"
        case .someFoundation: return "有基础"
        case .proficient: return "熟练掌握"
        }
    }
    
    var description: String {
        switch self {
        case .zero: return "从未接触该科目，需要从头学习"
        case .someFoundation: return "有一定了解，需系统复习"
        case .proficient: return "基础扎实，主要巩固提升"
        }
    }
    
    var weightCoefficient: Double {
        switch self {
        case .zero: return 0.2
        case .someFoundation: return 0.7
        case .proficient: return 1.0
        }
    }
    
    var actualCoefficient: Double {
        1.0 - weightCoefficient
    }
}

// MARK: - 科目优先级枚举
enum SubjectPriority: Int, Codable, CaseIterable, Identifiable {
    case core = 1
    case auxiliary = 2
    case interview = 3
    
    var id: Int { rawValue }
    
    var displayName: String {
        switch self {
        case .core: return "必考核心"
        case .auxiliary: return "选考辅助"
        case .interview: return "复试加试"
        }
    }
    
    var description: String {
        switch self {
        case .core: return "考研必考科目，核心重点"
        case .auxiliary: return "辅助科目，适度投入"
        case .interview: return "复试相关，提前准备"
        }
    }
    
    var weightCoefficient: Double {
        switch self {
        case .core: return 1.2
        case .auxiliary: return 0.8
        case .interview: return 0.5
        }
    }
}

// MARK: - 复习轮次枚举
enum ReviewPhase: Int, Codable, CaseIterable, Identifiable {
    case foundation = 1
    case reinforcement = 2
    case sprint = 3
    
    var id: Int { rawValue }
    
    var displayName: String {
        switch self {
        case .foundation: return "基础轮"
        case .reinforcement: return "强化轮"
        case .sprint: return "冲刺轮"
        }
    }
    
    var description: String {
        switch self {
        case .foundation: return "搭建知识框架、通读教材、夯实基础"
        case .reinforcement: return "真题刷题、重难点突破、强化知识点"
        case .sprint: return "背诵记忆、模拟考试、押题复盘"
        }
    }
    
    var icon: String {
        switch self {
        case .foundation: return "book.fill"
        case .reinforcement: return "hammer.fill"
        case .sprint: return "flag.checkered.fill"
        }
    }
}

// MARK: - 科目类型枚举
enum SubjectCategory: String, Codable {
    case politics = "政治"
    case english = "英语"
    case math = "数学"
    case professional = "专业课"
    
    static func fromCode(code: String) -> SubjectCategory {
        if code == "101" { return .politics }
        if code.hasPrefix("201") || code.hasPrefix("204") { return .english }
        if code.hasPrefix("301") || code.hasPrefix("302") || code.hasPrefix("303") { return .math }
        return .professional
    }
}

// MARK: - Subject扩展方法
extension Subject {
    var formattedStudyTime: String {
        let hours = Int(totalStudyTime) / 3600
        let minutes = (Int(totalStudyTime) % 3600) / 60
        if hours > 0 {
            return "\(hours)小时\(minutes)分钟"
        }
        return "\(minutes)分钟"
    }
    
    var formattedTotalHours: String {
        if totalPlannedHours >= 1 {
            return String(format: "%.1f小时", totalPlannedHours)
        }
        return String(format: "%.0f分钟", totalPlannedHours * 60)
    }
    
    var formattedDailyTime: String {
        if dailyRecommendedMinutes >= 60 {
            let hours = dailyRecommendedMinutes / 60
            let minutes = dailyRecommendedMinutes % 60
            if minutes > 0 {
                return "\(hours)小时\(minutes)分钟"
            }
            return "\(hours)小时"
        }
        return "\(dailyRecommendedMinutes)分钟"
    }
    
    func calculateWeightCoefficient() -> Double {
        let scoreWeight = (fullScore / 500.0) * 0.4
        let difficultyWeight = difficulty.weightCoefficient * 0.3
        let baseLevelWeight = baseLevel.actualCoefficient * 0.2
        let priorityWeight = priority.weightCoefficient * 0.1
        
        return scoreWeight + difficultyWeight + baseLevelWeight + priorityWeight
    }
    
    func participatesInPhase(_ phase: ReviewPhase) -> Bool {
        reviewPhases.contains(phase)
    }
}