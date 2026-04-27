//
//  PlanningService.swift
//  ClearStudy
//
//  智能时长分配算法服务 - 核心规划引擎
//

import Foundation

// MARK: - 规划服务
class PlanningService {
    
    // MARK: - 分轮次时长分配权重
    
    // 基础轮权重（数学/专业课70%，英语20%，政治10%）
    static let foundationWeights: [SubjectCategory: Double] = [
        .math: 0.70,
        .professional: 0.70,
        .english: 0.20,
        .politics: 0.10
    ]
    
    // 强化轮权重（数学/专业课55%，英语25%，政治20%）
    static let reinforcementWeights: [SubjectCategory: Double] = [
        .math: 0.55,
        .professional: 0.55,
        .english: 0.25,
        .politics: 0.20
    ]
    
    // 冲刺轮权重（政治/专业课70%，英语20%，数学10%）
    static let sprintWeights: [SubjectCategory: Double] = [
        .politics: 0.70,
        .professional: 0.70,
        .english: 0.20,
        .math: 0.10
    ]
    
    // MARK: - 核心计算方法
    
    /// 计算所有科目的智能规划
    static func calculateAllSubjects(
        subjects: [Subject],
        globalSettings: GlobalSettings
    ) {
        guard !subjects.isEmpty else { return }
        
        // 1. 计算总权重系数之和
        let totalWeight = subjects.reduce(0.0) { $0 + $1.calculateWeightCoefficient() }
        
        guard totalWeight > 0 else { return }
        
        // 2. 计算总可用学习时长池（小时）
        let totalHoursPool = globalSettings.totalStudyHoursPool
        
        // 3. 计算各轮次天数
        let foundationDays = globalSettings.foundationDays
        let reinforcementDays = globalSettings.reinforcementDays
        let sprintDays = globalSettings.sprintDays
        
        // 4. 短周期适配（不足1个月）
        let isShortTerm = globalSettings.isShortTermPreparation
        
        for subject in subjects {
            if isShortTerm {
                // 短期备考：合并三轮为冲刺轮
                calculateShortTermPlan(
                    subject: subject,
                    totalWeight: totalWeight,
                    totalHoursPool: totalHoursPool,
                    totalDays: globalSettings.daysUntilExam,
                    globalSettings: globalSettings
                )
            } else {
                // 正常三轮复习规划
                calculateNormalPlan(
                    subject: subject,
                    totalWeight: totalWeight,
                    totalHoursPool: totalHoursPool,
                    foundationDays: foundationDays,
                    reinforcementDays: reinforcementDays,
                    sprintDays: sprintDays,
                    globalSettings: globalSettings
                )
            }
        }
    }
    
    /// 短期备考规划（冲刺模式）
    private static func calculateShortTermPlan(
        subject: Subject,
        totalWeight: Double,
        totalHoursPool: Double,
        totalDays: Int,
        globalSettings: GlobalSettings
    ) {
        let subjectWeight = subject.calculateWeightCoefficient()
        let weightRatio = subjectWeight / totalWeight
        
        // 总分配时长
        let totalHours = totalHoursPool * weightRatio
        
        // 短期全部作为冲刺轮
        // 优先为政治、专业课分配更多时长
        let category = subject.category
        let sprintMultiplier = (category == .politics || category == .professional) ? 1.3 : 1.0
        
        subject.totalPlannedHours = totalHours * sprintMultiplier
        subject.foundationHours = 0
        subject.reinforcementHours = 0
        subject.sprintHours = totalHours * sprintMultiplier
        
        // 每日推荐时长
        let dailyMinutes = Int((totalHours * 60 / Double(totalDays)))
        subject.dailyRecommendedMinutes = max(30, min(dailyMinutes, Int(globalSettings.dailyTotalHours * 60)))
    }
    
    /// 正常三轮复习规划
    private static func calculateNormalPlan(
        subject: Subject,
        totalWeight: Double,
        totalHoursPool: Double,
        foundationDays: Int,
        reinforcementDays: Int,
        sprintDays: Int,
        globalSettings: GlobalSettings
    ) {
        let subjectWeight = subject.calculateWeightCoefficient()
        let weightRatio = subjectWeight / totalWeight
        
        // 总分配时长
        let totalHours = totalHoursPool * weightRatio
        
        // 获取科目类型
        let category = subject.category
        
        // 各轮次时长分配
        var foundationHours: Double = 0
        var reinforcementHours: Double = 0
        var sprintHours: Double = 0
        
        // 基础轮
        if foundationDays > 0 && subject.participatesInPhase(.foundation) {
            let baseWeight = foundationWeights[category] ?? 0.5
            // 零基础加权1.2倍
            let zeroBaseMultiplier = subject.baseLevel == .zero ? 1.2 : 1.0
            foundationHours = totalHours * 0.35 * baseWeight * zeroBaseMultiplier
        }
        
        // 强化轮
        if reinforcementDays > 0 && subject.participatesInPhase(.reinforcement) {
            let baseWeight = reinforcementWeights[category] ?? 0.5
            // 困难科目加权1.1倍
            let hardMultiplier = subject.difficulty == .hard ? 1.1 : 1.0
            reinforcementHours = totalHours * 0.40 * baseWeight * hardMultiplier
        }
        
        // 冲刺轮
        if sprintDays > 0 && subject.participatesInPhase(.sprint) {
            let baseWeight = sprintWeights[category] ?? 0.5
            // 高优先级加权1.2倍
            let priorityMultiplier = subject.priority == .core ? 1.2 : 1.0
            sprintHours = totalHours * 0.25 * baseWeight * priorityMultiplier
        }
        
        // 总时长校准（确保总和等于总分配时长）
        let calculatedTotal = foundationHours + reinforcementHours + sprintHours
        if calculatedTotal > 0 {
            let correctionRatio = totalHours / calculatedTotal
            foundationHours *= correctionRatio
            reinforcementHours *= correctionRatio
            sprintHours *= correctionRatio
        }
        
        subject.totalPlannedHours = totalHours
        subject.foundationHours = foundationHours
        subject.reinforcementHours = reinforcementHours
        subject.sprintHours = sprintHours
        
        // 计算每日推荐时长
        // 根据当前所处轮次计算
        let now = Date()
        let examDate = globalSettings.examDate
        
        // 判断当前轮次
        let currentPhase: ReviewPhase
        if now < globalSettings.foundationPhaseEndDate {
            currentPhase = .foundation
        } else if now < globalSettings.reinforcementPhaseEndDate {
            currentPhase = .reinforcement
        } else {
            currentPhase = .sprint
        }
        
        // 计算当前轮次的每日时长
        let currentPhaseHours: Double
        let currentPhaseDays: Int
        
        switch currentPhase {
        case .foundation:
            currentPhaseHours = foundationHours
            currentPhaseDays = foundationDays
        case .reinforcement:
            currentPhaseHours = reinforcementHours
            currentPhaseDays = reinforcementDays
        case .sprint:
            currentPhaseHours = sprintHours
            currentPhaseDays = sprintDays
        }
        
        let dailyMinutes = currentPhaseDays > 0 ? Int(currentPhaseHours * 60 / Double(currentPhaseDays)) : 0
        
        // 保障最低30分钟，不超过每日总时长
        subject.dailyRecommendedMinutes = max(30, min(dailyMinutes, Int(globalSettings.dailyTotalHours * 60)))
    }
    
    // MARK: - 单科目快速计算
    
    /// 计算单个科目的规划预览（添加科目时使用）
    static func calculateSingleSubjectPreview(
        subject: Subject,
        existingSubjects: [Subject],
        globalSettings: GlobalSettings
    ) -> SubjectPlanPreview {
        
        // 临时添加到科目列表计算
        let allSubjects = existingSubjects + [subject]
        let totalWeight = allSubjects.reduce(0.0) { $0 + $1.calculateWeightCoefficient() }
        
        let subjectWeight = subject.calculateWeightCoefficient()
        let weightRatio = subjectWeight / totalWeight
        
        let totalHoursPool = globalSettings.totalStudyHoursPool
        let totalHours = totalHoursPool * weightRatio
        
        // 计算各轮次时长
        let category = subject.category
        let foundationDays = globalSettings.foundationDays
        let reinforcementDays = globalSettings.reinforcementDays
        let sprintDays = globalSettings.sprintDays
        
        var foundationHours: Double = 0
        var reinforcementHours: Double = 0
        var sprintHours: Double = 0
        
        // 基础轮
        if foundationDays > 0 {
            let baseWeight = foundationWeights[category] ?? 0.5
            let zeroBaseMultiplier = subject.baseLevel == .zero ? 1.2 : 1.0
            foundationHours = totalHours * 0.35 * baseWeight * zeroBaseMultiplier
        }
        
        // 强化轮
        if reinforcementDays > 0 {
            let baseWeight = reinforcementWeights[category] ?? 0.5
            let hardMultiplier = subject.difficulty == .hard ? 1.1 : 1.0
            reinforcementHours = totalHours * 0.40 * baseWeight * hardMultiplier
        }
        
        // 冲刺轮
        if sprintDays > 0 {
            let baseWeight = sprintWeights[category] ?? 0.5
            let priorityMultiplier = subject.priority == .core ? 1.2 : 1.0
            sprintHours = totalHours * 0.25 * baseWeight * priorityMultiplier
        }
        
        // 校准
        let calculatedTotal = foundationHours + reinforcementHours + sprintHours
        if calculatedTotal > 0 {
            let correctionRatio = totalHours / calculatedTotal
            foundationHours *= correctionRatio
            reinforcementHours *= correctionRatio
            sprintHours *= correctionRatio
        }
        
        // 每日推荐（以基础轮为例）
        let dailyMinutes = foundationDays > 0 ? Int(foundationHours * 60 / Double(foundationDays)) : 30
        
        return SubjectPlanPreview(
            totalHours: totalHours,
            foundationHours: foundationHours,
            reinforcementHours: reinforcementHours,
            sprintHours: sprintHours,
            dailyMinutes: max(30, dailyMinutes),
            weightCoefficient: subjectWeight,
            weightRatio: weightRatio,
            category: category
        )
    }
}

// MARK: - 科目规划预览数据
struct SubjectPlanPreview {
    let totalHours: Double
    let foundationHours: Double
    let reinforcementHours: Double
    let sprintHours: Double
    let dailyMinutes: Int
    let weightCoefficient: Double
    let weightRatio: Double
    let category: SubjectCategory
    
    var formattedTotalHours: String {
        if totalHours >= 1 {
            return String(format: "%.1f小时", totalHours)
        }
        return String(format: "%.0f分钟", totalHours * 60)
    }
    
    var formattedDailyTime: String {
        if dailyMinutes >= 60 {
            let hours = dailyMinutes / 60
            let minutes = dailyMinutes % 60
            if minutes > 0 {
                return "\(hours)小时\(minutes)分钟"
            }
            return "\(hours)小时"
        }
        return "\(dailyMinutes)分钟"
    }
    
    var formattedFoundationHours: String {
        if foundationHours >= 1 {
            return String(format: "%.1f小时", foundationHours)
        }
        return String(format: "%.0f分钟", foundationHours * 60)
    }
    
    var formattedReinforcementHours: String {
        if reinforcementHours >= 1 {
            return String(format: "%.1f小时", reinforcementHours)
        }
        return String(format: "%.0f分钟", reinforcementHours * 60)
    }
    
    var formattedSprintHours: String {
        if sprintHours >= 1 {
            return String(format: "%.1f小时", sprintHours)
        }
        return String(format: "%.0f分钟", sprintHours * 60)
    }
    
    var weightPercentage: String {
        String(format: "%.1f%%", weightRatio * 100)
    }
}

// MARK: - 科目满分分值映射
struct SubjectScoreMapping {
    static let scoreMap: [String: Double] = [
        // 公共课
        "101": 100,   // 思想政治理论
        "201": 100,   // 英语一
        "204": 100,   // 英语二
        "202": 100,   // 俄语
        "203": 100,   // 日语
        "301": 150,   // 数学一
        "302": 150,   // 数学二
        "303": 150,   // 数学三

        // 统考专业课
        "306": 150,   // 临床医学综合能力（西医）
        "307": 150,   // 临床医学综合能力（中医）
        "308": 150,   // 护理综合
        "311": 300,   // 教育学专业基础综合
        "312": 300,   // 心理学专业基础综合
        "313": 300,   // 历史学专业基础
        "314": 150,   // 数学（农）
        "315": 150,   // 化学（农）
        "397": 150,   // 法硕联考专业基础（非法学）
        "398": 150,   // 法硕联考专业基础（法学）
        "497": 150,   // 法硕联考综合（非法学）
        "498": 150,   // 法硕联考综合（法学）
        "408": 150,   // 计算机学科专业基础
        "346": 150,   // 体育综合
        "347": 150,   // 药学综合
        "352": 150,   // 口腔医学
        "353": 150,   // 公共卫生综合
        "414": 150,   // 植物生理学与生物化学
        "415": 150,   // 动物生理学与生物化学

        // 联考
        "199": 200,   // 管理类联考综合能力
        "396": 150,   // 经济类联考综合能力
    ]

    static func getScore(for code: String) -> Double {
        scoreMap[code] ?? 150  // 默认150分（专业课常见分值）
    }
}

// MARK: - 书籍级别规划扩展
extension PlanningService {
    
    /// 计算科目下书籍的时间分配
    static func calculateBooksPlan(
        books: [Book],
        subject: Subject,
        globalSettings: GlobalSettings
    ) {
        guard !books.isEmpty else { return }

        // 计算书籍总权重
        let totalBookWeight = books.reduce(0.0) { $0 + $1.priority.weightCoefficient * $1.estimatedHours }
        guard totalBookWeight > 0 else { return }

        // 获取科目每日推荐时间
        let subjectDailyMinutes = subject.dailyRecommendedMinutes

        // 计算当前轮次
        let currentPhase: ReviewPhase
        let now = Date()
        if now < globalSettings.foundationPhaseEndDate {
            currentPhase = .foundation
        } else if now < globalSettings.reinforcementPhaseEndDate {
            currentPhase = .reinforcement
        } else {
            currentPhase = .sprint
        }

        // 为每本书分配每日推荐时间
        for book in books {
            // 检查书籍是否参与当前轮次
            if !book.reviewPhases.contains(currentPhase) {
                book.status = book.completedHours >= book.estimatedHours ? .completed : .reviewing
                continue
            }

            // 计算权重比例
            let bookWeight = book.priority.weightCoefficient * book.estimatedHours
            let weightRatio = bookWeight / totalBookWeight

            // 分配每日分钟数
            let dailyMinutes = Int(Double(subjectDailyMinutes) * weightRatio)

            // 更新书籍状态
            if book.completedHours >= book.estimatedHours {
                book.status = .completed
            } else if book.completedHours > 0 {
                book.status = .inProgress
            } else {
                book.status = .notStarted
            }

            // 根据轮次计算每本书的阶段时长
            calculateBookPhaseHours(book: book, subject: subject, currentPhase: currentPhase)
        }
    }

    /// 计算单本书在各轮次的时长分配
    private static func calculateBookPhaseHours(
        book: Book,
        subject: Subject,
        currentPhase: ReviewPhase
    ) {
        // 根据书籍预估时长和科目总时长计算
        // 基础轮：教材精读阶段
        // 强化轮：刷题突破阶段
        // 冲刺轮：背诵记忆阶段
    }

    /// 获取书籍的每日推荐学习时间
    static func getBookDailyRecommendedMinutes(
        book: Book,
        allBooks: [Book],
        subjectDailyMinutes: Int
    ) -> Int {
        guard !allBooks.isEmpty else { return 30 }

        let totalWeight = allBooks.reduce(0.0) { $0 + $1.priority.weightCoefficient * max($1.estimatedHours - $1.completedHours, 0) }
        guard totalWeight > 0 else { return 30 }

        let remainingHours = max(book.estimatedHours - book.completedHours, 0)
        let bookWeight = book.priority.weightCoefficient * remainingHours
        let weightRatio = bookWeight / totalWeight

        return max(15, Int(Double(subjectDailyMinutes) * weightRatio))
    }

    /// 计算书籍完成预估天数
    static func estimateBookCompletionDays(
        book: Book,
        dailyMinutes: Int
    ) -> Int {
        guard dailyMinutes > 0 else { return 0 }

        let remainingHours = book.remainingHours
        let dailyHours = Double(dailyMinutes) / 60.0

        return Int(ceil(remainingHours / dailyHours))
    }

    /// 获取书籍学习优先级排序
    static func sortBooksByPriority(books: [Book], currentPhase: ReviewPhase) -> [Book] {
        return books
            .filter { $0.reviewPhases.contains(currentPhase) && $0.remainingHours > 0 }
            .sorted {
                // 优先级高的排前面
                if $0.priority != $1.priority {
                    return $0.priority.rawValue < $1.priority.rawValue
                }
                // 剩余时间短的排前面（更容易完成）
                return $0.remainingHours < $1.remainingHours
            }
    }

    /// 获取今日应学习的书籍列表
    static func getTodayRecommendedBooks(
        books: [Book],
        subjectDailyMinutes: Int,
        currentPhase: ReviewPhase
    ) -> [(book: Book, minutes: Int)] {
        let relevantBooks = sortBooksByPriority(books: books, currentPhase: currentPhase)

        var result: [(book: Book, minutes: Int)] = []
        var remainingMinutes = subjectDailyMinutes

        for book in relevantBooks {
            guard remainingMinutes > 0 else { break }

            let bookMinutes = getBookDailyRecommendedMinutes(
                book: book,
                allBooks: relevantBooks,
                subjectDailyMinutes: remainingMinutes
            )

            let allocatedMinutes = min(bookMinutes, remainingMinutes)
            result.append((book: book, minutes: allocatedMinutes))
            remainingMinutes -= allocatedMinutes
        }

        return result
    }
}