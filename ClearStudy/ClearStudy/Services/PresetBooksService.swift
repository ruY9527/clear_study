//
//  PresetBooksService.swift
//  ClearStudy
//
//  预设书籍数据服务 - 为常见科目提供预设书籍列表
//

import Foundation

// MARK: - 预设书籍信息结构
struct PresetBookInfo: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let author: String
    let totalPages: Int
    let estimatedHours: Double
    let priority: BookPriority
    let order: Int
    let reviewPhases: [ReviewPhase]
    
    init(
        name: String,
        author: String = "",
        totalPages: Int = 0,
        estimatedHours: Double,
        priority: BookPriority = .normal,
        order: Int = 0,
        reviewPhases: [ReviewPhase] = ReviewPhase.allCases
    ) {
        self.name = name
        self.author = author
        self.totalPages = totalPages
        self.estimatedHours = estimatedHours
        self.priority = priority
        self.order = order
        self.reviewPhases = reviewPhases
    }
    
    func toBook(subjectId: UUID) -> Book {
        Book(
            subjectId: subjectId,
            name: name,
            author: author,
            totalPages: totalPages,
            estimatedHours: estimatedHours,
            priority: priority,
            status: .notStarted,
            reviewPhases: reviewPhases,
            isCustom: false,
            order: order
        )
    }
}

// MARK: - 预设书籍数据服务
struct PresetBooksService {
    
    // MARK: - 获取科目对应的预设书籍列表
    static func getPresetBooks(for subjectCode: String) -> [PresetBookInfo] {
        // 408 计算机学科专业基础综合
        if subjectCode == "408" {
            return computer408Books
        }
        
        // 数学系列
        if subjectCode.hasPrefix("301") { // 数学一
            return math1Books
        }
        if subjectCode.hasPrefix("302") { // 数学二
            return math2Books
        }
        if subjectCode.hasPrefix("303") { // 数学三
            return math3Books
        }
        
        // 政治
        if subjectCode == "101" {
            return politicsBooks
        }
        
        // 英语
        if subjectCode.hasPrefix("201") { // 英语一
            return english1Books
        }
        if subjectCode.hasPrefix("204") { // 英语二
            return english2Books
        }
        
        // 法律硕士
        if subjectCode == "397" || subjectCode == "497" { // 法硕联考专业基础/综合
            return lawBooks
        }
        
        // 教育学
        if subjectCode == "311" || subjectCode == "333" {
            return educationBooks
        }
        
        // 心理学
        if subjectCode == "312" {
            return psychologyBooks
        }
        
        // 历史学
        if subjectCode == "313" {
            return historyBooks
        }
        
        // 临床医学
        if subjectCode == "306" || subjectCode == "307" || subjectCode == "308" {
            return medicalBooks
        }
        
        // 经济类联考
        if subjectCode == "396" {
            return economicLogicBooks
        }
        
        // 管理类联考
        if subjectCode == "199" { // 管理类联考综合能力
            return managementBooks
        }
        
        // 其他自命题科目返回空列表，需要用户自定义
        return []
    }
    
    // MARK: - 检查科目是否有预设书籍
    static func hasPresetBooks(for subjectCode: String) -> Bool {
        !getPresetBooks(for: subjectCode).isEmpty
    }
    
    // MARK: - 408 计算机学科专业基础综合书籍
    static let computer408Books: [PresetBookInfo] = [
        PresetBookInfo(
            name: "数据结构",
            author: "严蔚敏/吴伟民",
            totalPages: 350,
            estimatedHours: 80,
            priority: .core,
            order: 1,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "计算机组成原理",
            author: "唐朔飞",
            totalPages: 400,
            estimatedHours: 90,
            priority: .core,
            order: 2,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "操作系统",
            author: "汤子瀛",
            totalPages: 300,
            estimatedHours: 60,
            priority: .core,
            order: 3,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "计算机网络",
            author: "谢希仁",
            totalPages: 350,
            estimatedHours: 50,
            priority: .core,
            order: 4,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "王道408复习全书",
            author: "王道论坛",
            totalPages: 800,
            estimatedHours: 120,
            priority: .core,
            order: 5,
            reviewPhases: [.reinforcement, .sprint]
        ),
        PresetBookInfo(
            name: "408历年真题",
            author: "",
            totalPages: 200,
            estimatedHours: 40,
            priority: .core,
            order: 6,
            reviewPhases: [.sprint]
        )
    ]
    
    // MARK: - 数学一书籍
    static let math1Books: [PresetBookInfo] = [
        PresetBookInfo(
            name: "高等数学（上册）",
            author: "同济大学",
            totalPages: 350,
            estimatedHours: 100,
            priority: .core,
            order: 1,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "高等数学（下册）",
            author: "同济大学",
            totalPages: 350,
            estimatedHours: 80,
            priority: .core,
            order: 2,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "线性代数",
            author: "同济大学",
            totalPages: 200,
            estimatedHours: 40,
            priority: .core,
            order: 3,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "概率论与数理统计",
            author: "浙江大学",
            totalPages: 300,
            estimatedHours: 50,
            priority: .core,
            order: 4,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "数学复习全书",
            author: "李永乐/李正元",
            totalPages: 600,
            estimatedHours: 80,
            priority: .core,
            order: 5,
            reviewPhases: [.reinforcement]
        ),
        PresetBookInfo(
            name: "数学历年真题解析",
            author: "李永乐",
            totalPages: 300,
            estimatedHours: 40,
            priority: .core,
            order: 6,
            reviewPhases: [.reinforcement, .sprint]
        ),
        PresetBookInfo(
            name: "数学660题",
            author: "李永乐",
            totalPages: 200,
            estimatedHours: 30,
            priority: .normal,
            order: 7,
            reviewPhases: [.reinforcement]
        ),
        PresetBookInfo(
            name: "数学冲刺模拟卷",
            author: "",
            totalPages: 100,
            estimatedHours: 20,
            priority: .normal,
            order: 8,
            reviewPhases: [.sprint]
        )
    ]
    
    // MARK: - 数学二书籍（不含概率论）
    static let math2Books: [PresetBookInfo] = [
        PresetBookInfo(
            name: "高等数学（上册）",
            author: "同济大学",
            totalPages: 350,
            estimatedHours: 120,
            priority: .core,
            order: 1,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "高等数学（下册）部分章节",
            author: "同济大学",
            totalPages: 200,
            estimatedHours: 60,
            priority: .core,
            order: 2,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "线性代数",
            author: "同济大学",
            totalPages: 200,
            estimatedHours: 50,
            priority: .core,
            order: 3,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "数学二复习全书",
            author: "李永乐",
            totalPages: 500,
            estimatedHours: 80,
            priority: .core,
            order: 4,
            reviewPhases: [.reinforcement]
        ),
        PresetBookInfo(
            name: "数学二历年真题",
            author: "李永乐",
            totalPages: 250,
            estimatedHours: 40,
            priority: .core,
            order: 5,
            reviewPhases: [.reinforcement, .sprint]
        )
    ]
    
    // MARK: - 数学三书籍
    static let math3Books: [PresetBookInfo] = [
        PresetBookInfo(
            name: "高等数学（微积分部分）",
            author: "同济大学",
            totalPages: 300,
            estimatedHours: 80,
            priority: .core,
            order: 1,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "线性代数",
            author: "同济大学",
            totalPages: 200,
            estimatedHours: 40,
            priority: .core,
            order: 2,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "概率论与数理统计",
            author: "浙江大学",
            totalPages: 300,
            estimatedHours: 50,
            priority: .core,
            order: 3,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "数学三复习全书",
            author: "李永乐",
            totalPages: 500,
            estimatedHours: 70,
            priority: .core,
            order: 4,
            reviewPhases: [.reinforcement]
        ),
        PresetBookInfo(
            name: "数学三历年真题",
            author: "李永乐",
            totalPages: 250,
            estimatedHours: 35,
            priority: .core,
            order: 5,
            reviewPhases: [.reinforcement, .sprint]
        )
    ]
    
    // MARK: - 政治书籍
    static let politicsBooks: [PresetBookInfo] = [
        PresetBookInfo(
            name: "马克思主义基本原理概论",
            author: "",
            totalPages: 150,
            estimatedHours: 25,
            priority: .core,
            order: 1,
            reviewPhases: [.reinforcement]
        ),
        PresetBookInfo(
            name: "毛泽东思想和中国特色社会主义理论体系概论",
            author: "",
            totalPages: 200,
            estimatedHours: 35,
            priority: .core,
            order: 2,
            reviewPhases: [.reinforcement]
        ),
        PresetBookInfo(
            name: "中国近现代史纲要",
            author: "",
            totalPages: 120,
            estimatedHours: 20,
            priority: .core,
            order: 3,
            reviewPhases: [.reinforcement]
        ),
        PresetBookInfo(
            name: "思想道德修养与法律基础",
            author: "",
            totalPages: 100,
            estimatedHours: 15,
            priority: .core,
            order: 4,
            reviewPhases: [.reinforcement]
        ),
        PresetBookInfo(
            name: "形势与政策",
            author: "",
            totalPages: 50,
            estimatedHours: 10,
            priority: .core,
            order: 5,
            reviewPhases: [.sprint]
        ),
        PresetBookInfo(
            name: "肖秀荣1000题",
            author: "肖秀荣",
            totalPages: 300,
            estimatedHours: 20,
            priority: .core,
            order: 6,
            reviewPhases: [.reinforcement]
        ),
        PresetBookInfo(
            name: "肖秀荣八套卷",
            author: "肖秀荣",
            totalPages: 100,
            estimatedHours: 15,
            priority: .core,
            order: 7,
            reviewPhases: [.sprint]
        ),
        PresetBookInfo(
            name: "肖秀荣四套卷",
            author: "肖秀荣",
            totalPages: 50,
            estimatedHours: 20,
            priority: .core,
            order: 8,
            reviewPhases: [.sprint]
        )
    ]
    
    // MARK: - 英语一书籍
    static let english1Books: [PresetBookInfo] = [
        PresetBookInfo(
            name: "考研英语词汇",
            author: "红宝书/恋练有词",
            totalPages: 400,
            estimatedHours: 60,
            priority: .core,
            order: 1,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "考研英语语法",
            author: "",
            totalPages: 150,
            estimatedHours: 20,
            priority: .normal,
            order: 2,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "考研英语阅读理解",
            author: "",
            totalPages: 200,
            estimatedHours: 40,
            priority: .core,
            order: 3,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "英语一历年真题",
            author: "",
            totalPages: 300,
            estimatedHours: 50,
            priority: .core,
            order: 4,
            reviewPhases: [.reinforcement]
        ),
        PresetBookInfo(
            name: "考研英语写作",
            author: "",
            totalPages: 100,
            estimatedHours: 20,
            priority: .core,
            order: 5,
            reviewPhases: [.sprint]
        )
    ]
    
    // MARK: - 英语二书籍
    static let english2Books: [PresetBookInfo] = [
        PresetBookInfo(
            name: "考研英语词汇",
            author: "红宝书/恋练有词",
            totalPages: 400,
            estimatedHours: 50,
            priority: .core,
            order: 1,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "考研英语语法",
            author: "",
            totalPages: 100,
            estimatedHours: 15,
            priority: .normal,
            order: 2,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "考研英语阅读理解",
            author: "",
            totalPages: 180,
            estimatedHours: 35,
            priority: .core,
            order: 3,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "英语二历年真题",
            author: "",
            totalPages: 250,
            estimatedHours: 40,
            priority: .core,
            order: 4,
            reviewPhases: [.reinforcement]
        ),
        PresetBookInfo(
            name: "考研英语写作",
            author: "",
            totalPages: 80,
            estimatedHours: 15,
            priority: .core,
            order: 5,
            reviewPhases: [.sprint]
        )
    ]
    
    // MARK: - 法律硕士书籍
    static let lawBooks: [PresetBookInfo] = [
        PresetBookInfo(
            name: "法理学",
            author: "",
            totalPages: 300,
            estimatedHours: 50,
            priority: .core,
            order: 1,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "宪法学",
            author: "",
            totalPages: 200,
            estimatedHours: 30,
            priority: .core,
            order: 2,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "中国法制史",
            author: "",
            totalPages: 250,
            estimatedHours: 40,
            priority: .core,
            order: 3,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "民法学",
            author: "",
            totalPages: 400,
            estimatedHours: 70,
            priority: .core,
            order: 4,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "刑法学",
            author: "",
            totalPages: 350,
            estimatedHours: 60,
            priority: .core,
            order: 5,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "法律硕士联考指南",
            author: "",
            totalPages: 600,
            estimatedHours: 80,
            priority: .core,
            order: 6,
            reviewPhases: [.reinforcement]
        )
    ]
    
    // MARK: - 教育学书籍
    static let educationBooks: [PresetBookInfo] = [
        PresetBookInfo(
            name: "教育学原理",
            author: "",
            totalPages: 350,
            estimatedHours: 50,
            priority: .core,
            order: 1,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "中国教育史",
            author: "",
            totalPages: 250,
            estimatedHours: 35,
            priority: .core,
            order: 2,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "外国教育史",
            author: "",
            totalPages: 250,
            estimatedHours: 35,
            priority: .core,
            order: 3,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "教育心理学",
            author: "",
            totalPages: 300,
            estimatedHours: 40,
            priority: .core,
            order: 4,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "教育研究方法",
            author: "",
            totalPages: 200,
            estimatedHours: 25,
            priority: .core,
            order: 5,
            reviewPhases: [.reinforcement]
        )
    ]
    
    // MARK: - 心理学书籍
    static let psychologyBooks: [PresetBookInfo] = [
        PresetBookInfo(
            name: "普通心理学",
            author: "",
            totalPages: 400,
            estimatedHours: 60,
            priority: .core,
            order: 1,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "发展心理学",
            author: "",
            totalPages: 300,
            estimatedHours: 40,
            priority: .core,
            order: 2,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "教育心理学",
            author: "",
            totalPages: 250,
            estimatedHours: 35,
            priority: .core,
            order: 3,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "实验心理学",
            author: "",
            totalPages: 350,
            estimatedHours: 50,
            priority: .core,
            order: 4,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "心理统计与测量",
            author: "",
            totalPages: 300,
            estimatedHours: 45,
            priority: .core,
            order: 5,
            reviewPhases: [.reinforcement]
        )
    ]
    
    // MARK: - 历史学书籍
    static let historyBooks: [PresetBookInfo] = [
        PresetBookInfo(
            name: "中国古代史",
            author: "",
            totalPages: 400,
            estimatedHours: 55,
            priority: .core,
            order: 1,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "中国近现代史",
            author: "",
            totalPages: 350,
            estimatedHours: 45,
            priority: .core,
            order: 2,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "世界古代中世纪史",
            author: "",
            totalPages: 300,
            estimatedHours: 40,
            priority: .core,
            order: 3,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "世界近现代史",
            author: "",
            totalPages: 350,
            estimatedHours: 45,
            priority: .core,
            order: 4,
            reviewPhases: [.foundation, .reinforcement]
        )
    ]
    
    // MARK: - 临床医学书籍
    static let medicalBooks: [PresetBookInfo] = [
        PresetBookInfo(
            name: "内科学",
            author: "",
            totalPages: 600,
            estimatedHours: 80,
            priority: .core,
            order: 1,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "外科学",
            author: "",
            totalPages: 500,
            estimatedHours: 70,
            priority: .core,
            order: 2,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "生理学",
            author: "",
            totalPages: 350,
            estimatedHours: 45,
            priority: .core,
            order: 3,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "生物化学",
            author: "",
            totalPages: 400,
            estimatedHours: 55,
            priority: .core,
            order: 4,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "病理学",
            author: "",
            totalPages: 300,
            estimatedHours: 40,
            priority: .core,
            order: 5,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "诊断学",
            author: "",
            totalPages: 400,
            estimatedHours: 50,
            priority: .core,
            order: 6,
            reviewPhases: [.reinforcement]
        )
    ]
    
    // MARK: - 经济类联考书籍
    static let economicLogicBooks: [PresetBookInfo] = [
        PresetBookInfo(
            name: "逻辑推理",
            author: "",
            totalPages: 300,
            estimatedHours: 40,
            priority: .core,
            order: 1,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "数学基础",
            author: "",
            totalPages: 250,
            estimatedHours: 35,
            priority: .core,
            order: 2,
            reviewPhases: [.foundation]
        ),
        PresetBookInfo(
            name: "写作",
            author: "",
            totalPages: 150,
            estimatedHours: 20,
            priority: .core,
            order: 3,
            reviewPhases: [.reinforcement, .sprint]
        )
    ]
    
    // MARK: - 管理类联考书籍
    static let managementBooks: [PresetBookInfo] = [
        PresetBookInfo(
            name: "数学基础",
            author: "",
            totalPages: 300,
            estimatedHours: 45,
            priority: .core,
            order: 1,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "逻辑推理",
            author: "",
            totalPages: 350,
            estimatedHours: 50,
            priority: .core,
            order: 2,
            reviewPhases: [.foundation, .reinforcement]
        ),
        PresetBookInfo(
            name: "写作",
            author: "",
            totalPages: 200,
            estimatedHours: 30,
            priority: .core,
            order: 3,
            reviewPhases: [.reinforcement, .sprint]
        )
    ]
}