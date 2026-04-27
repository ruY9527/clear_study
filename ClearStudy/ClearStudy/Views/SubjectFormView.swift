//
//  SubjectFormView.swift
//  ClearStudy
//
//  科目表单视图 - 支持搜索下拉、属性采集、智能规划
//

import SwiftUI
import SwiftData

// MARK: - 预设科目数据
struct PresetSubject: Identifiable, Hashable {
    let id = UUID()
    let code: String
    let name: String
    let difficulty: Difficulty
    let category: String
    let fullScore: Double

    static let allPresets: [PresetSubject] = [
        // ==================== 全国统考科目 ====================
        
        // 思想政治理论
        PresetSubject(code: "101", name: "思想政治理论", difficulty: .medium, category: "全国统考", fullScore: 100),
        
        // 外语类
        PresetSubject(code: "201", name: "英语一", difficulty: .medium, category: "全国统考", fullScore: 100),
        PresetSubject(code: "204", name: "英语二", difficulty: .medium, category: "全国统考", fullScore: 100),
        PresetSubject(code: "202", name: "俄语", difficulty: .medium, category: "全国统考", fullScore: 100),
        PresetSubject(code: "203", name: "日语", difficulty: .medium, category: "全国统考", fullScore: 100),
        
        // 数学类
        PresetSubject(code: "301", name: "数学一", difficulty: .hard, category: "全国统考", fullScore: 150),
        PresetSubject(code: "302", name: "数学二", difficulty: .hard, category: "全国统考", fullScore: 150),
        PresetSubject(code: "303", name: "数学三", difficulty: .hard, category: "全国统考", fullScore: 150),
        
        // 医学类统考
        PresetSubject(code: "306", name: "临床医学综合能力（西医）", difficulty: .hard, category: "全国统考", fullScore: 150),
        PresetSubject(code: "307", name: "临床医学综合能力（中医）", difficulty: .hard, category: "全国统考", fullScore: 150),
        PresetSubject(code: "308", name: "护理综合", difficulty: .hard, category: "全国统考", fullScore: 150),
        PresetSubject(code: "352", name: "口腔医学", difficulty: .hard, category: "全国统考", fullScore: 150),
        PresetSubject(code: "353", name: "公共卫生综合", difficulty: .hard, category: "全国统考", fullScore: 150),
        
        // 教育类统考
        PresetSubject(code: "311", name: "教育学专业基础综合", difficulty: .medium, category: "全国统考", fullScore: 300),
        PresetSubject(code: "312", name: "心理学专业基础综合", difficulty: .medium, category: "全国统考", fullScore: 300),
        
        // 历史类统考
        PresetSubject(code: "313", name: "历史学专业基础", difficulty: .medium, category: "全国统考", fullScore: 300),
        
        // 农学类统考
        PresetSubject(code: "314", name: "数学（农）", difficulty: .hard, category: "全国统考", fullScore: 150),
        PresetSubject(code: "315", name: "化学（农）", difficulty: .hard, category: "全国统考", fullScore: 150),
        PresetSubject(code: "414", name: "植物生理学与生物化学", difficulty: .hard, category: "全国统考", fullScore: 150),
        PresetSubject(code: "415", name: "动物生理学与生物化学", difficulty: .hard, category: "全国统考", fullScore: 150),
        
        // 法律类统考
        PresetSubject(code: "397", name: "法硕联考专业基础（非法学）", difficulty: .medium, category: "全国统考", fullScore: 150),
        PresetSubject(code: "398", name: "法硕联考专业基础（法学）", difficulty: .medium, category: "全国统考", fullScore: 150),
        PresetSubject(code: "497", name: "法硕联考综合（非法学）", difficulty: .medium, category: "全国统考", fullScore: 150),
        PresetSubject(code: "498", name: "法硕联考综合（法学）", difficulty: .medium, category: "全国统考", fullScore: 150),
        
        // 管理类/经济类联考
        PresetSubject(code: "199", name: "管理类联考综合能力", difficulty: .medium, category: "全国统考", fullScore: 200),
        PresetSubject(code: "396", name: "经济类联考综合能力", difficulty: .medium, category: "全国统考", fullScore: 150),
        
        // 计算机统考
        PresetSubject(code: "408", name: "计算机学科专业基础", difficulty: .hard, category: "全国统考", fullScore: 150),
        
        // 体育/药学统考
        PresetSubject(code: "346", name: "体育综合", difficulty: .medium, category: "全国统考", fullScore: 150),
        PresetSubject(code: "347", name: "药学综合", difficulty: .hard, category: "全国统考", fullScore: 150),
        
        // ==================== 专业课（默认150分）====================
        PresetSubject(code: "801", name: "经济学综合", difficulty: .medium, category: "经济类", fullScore: 150),
        PresetSubject(code: "802", name: "宏观经济学", difficulty: .medium, category: "经济类", fullScore: 150),
        PresetSubject(code: "803", name: "微观经济学", difficulty: .medium, category: "经济类", fullScore: 150),
        PresetSubject(code: "811", name: "机械原理", difficulty: .hard, category: "工学类", fullScore: 150),
        PresetSubject(code: "812", name: "机械设计", difficulty: .hard, category: "工学类", fullScore: 150),
        PresetSubject(code: "813", name: "自动控制原理", difficulty: .hard, category: "工学类", fullScore: 150),
        PresetSubject(code: "814", name: "电路原理", difficulty: .hard, category: "工学类", fullScore: 150),
        PresetSubject(code: "815", name: "电子技术基础", difficulty: .hard, category: "工学类", fullScore: 150),
        PresetSubject(code: "824", name: "材料力学", difficulty: .hard, category: "工学类", fullScore: 150),
        PresetSubject(code: "825", name: "结构力学", difficulty: .hard, category: "工学类", fullScore: 150),
        PresetSubject(code: "701", name: "法理学", difficulty: .medium, category: "法学类", fullScore: 150),
        PresetSubject(code: "704", name: "民法学", difficulty: .medium, category: "法学类", fullScore: 150),
        PresetSubject(code: "705", name: "刑法学", difficulty: .medium, category: "法学类", fullScore: 150),
        
        // 自定义
        PresetSubject(code: "自定", name: "自定义科目", difficulty: .medium, category: "其他", fullScore: 150)
    ]

    static var groupedPresets: [String: [PresetSubject]] {
        Dictionary(grouping: allPresets, by: { $0.category })
    }
}

struct SubjectFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var globalSettings: GlobalSettings
    @Query(sort: \Subject.createdAt) private var existingSubjects: [Subject]
    
    let subject: Subject?
    
    // 基础信息
    @State private var code: String = ""
    @State private var name: String = ""
    @State private var selectedPreset: PresetSubject?
    
    // 科目属性
    @State private var fullScore: Double = 100
    @State private var difficulty: Difficulty = .medium
    @State private var baseLevel: BaseLevel = .someFoundation
    @State private var priority: SubjectPriority = .core
    @State private var selectedPhases: Set<ReviewPhase> = Set(ReviewPhase.allCases)
    
    // 备注
    @State private var note: String = ""
    
    // UI状态
    @State private var showCodeDropdown = false
    @State private var showNameDropdown = false
    @State private var codeSearchText = ""
    @State private var nameSearchText = ""
    @State private var showingValidationError = false
    @State private var validationMessage = ""
    @State private var showPlanPreview = false
    @State private var planPreview: SubjectPlanPreview?
    
    private var isEditing: Bool { subject != nil }
    
    init(subject: Subject?) {
        self.subject = subject
        if let subject = subject {
            _code = State(initialValue: subject.code)
            _name = State(initialValue: subject.name)
            _fullScore = State(initialValue: subject.fullScore)
            _difficulty = State(initialValue: subject.difficulty)
            _baseLevel = State(initialValue: subject.baseLevel)
            _priority = State(initialValue: subject.priority)
            _note = State(initialValue: subject.note)
            _selectedPhases = State(initialValue: Set(subject.reviewPhases))
        }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // 基础信息区
                    basicInfoSection
                    
                    // 科目属性区
                    subjectAttributesSection
                    
                    // 备注区
                    noteSection
                }
                .padding()
            }
            .navigationTitle(isEditing ? "编辑科目" : "添加科目")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { saveSubject() }
                        .fontWeight(.semibold)
                }
            }
            .sheet(isPresented: $showPlanPreview) {
                if let preview = planPreview {
                    PlanPreviewView(
                        preview: preview,
                        code: code,
                        name: name,
                        onConfirm: { saveWithPlan() }
                    )
                }
            }
            .alert("验证失败", isPresented: $showingValidationError) {
                Button("确定", role: .cancel) {}
            } message: {
                Text(validationMessage)
            }
        }
    }
    
    // MARK: - 基础信息区
    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader(title: "科目信息", icon: "book.fill")
            
            // 科目代码搜索下拉
            VStack(alignment: .leading, spacing: 8) {
                Text("科目代码")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                SearchableDropdown(
                    placeholder: "搜索科目代码",
                    searchText: $codeSearchText,
                    selectedValue: code,
                    showDropdown: $showCodeDropdown,
                    displayText: { preset in "\(preset.code) - \(preset.name)" },
                    items: PresetSubject.allPresets,
                    groupedItems: PresetSubject.groupedPresets,
                    onSelect: { selectPreset($0) },
                    onCustomInput: { handleCustomCode($0) }
                )
            }
            
            // 科目名称
            VStack(alignment: .leading, spacing: 8) {
                Text("科目名称")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                SearchableDropdown(
                    placeholder: "搜索科目名称",
                    searchText: $nameSearchText,
                    selectedValue: name,
                    showDropdown: $showNameDropdown,
                    displayText: { preset in "\(preset.name) (\(preset.code))" },
                    items: PresetSubject.allPresets,
                    groupedItems: PresetSubject.groupedPresets,
                    onSelect: { selectPreset($0) },
                    onCustomInput: { handleCustomName($0) }
                )
            }
            
            // 满分分值
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("满分分值")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("\(Int(fullScore))分")
                        .font(.headline)
                        .foregroundColor(.blue)
                }
                
                Slider(value: $fullScore, in: 50...300, step: 10)
                    .accentColor(.blue)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - 科目属性区
    private var subjectAttributesSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            sectionHeader(title: "科目属性", icon: "slider.horizontal.3")
            
            // 备考难度
            VStack(alignment: .leading, spacing: 8) {
                Text("备考难度")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 12) {
                    ForEach(Difficulty.allCases) { diff in
                        DifficultyButton(
                            difficulty: diff,
                            isSelected: difficulty == diff,
                            onTap: { difficulty = diff }
                        )
                    }
                }
            }
            
            // 个人基础
            VStack(alignment: .leading, spacing: 8) {
                Text("个人基础")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 12) {
                    ForEach(BaseLevel.allCases) { level in
                        BaseLevelButton(
                            level: level,
                            isSelected: baseLevel == level,
                            onTap: { baseLevel = level }
                        )
                    }
                }
            }
            
            // 科目优先级
            VStack(alignment: .leading, spacing: 8) {
                Text("科目优先级")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 12) {
                    ForEach(SubjectPriority.allCases) { pri in
                        PriorityButton(
                            priority: pri,
                            isSelected: priority == pri,
                            onTap: { priority = pri }
                        )
                    }
                }
            }
            
            // 复习轮次
            VStack(alignment: .leading, spacing: 8) {
                Text("复习轮次")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 12) {
                    ForEach(ReviewPhase.allCases) { phase in
                        PhaseButton(
                            phase: phase,
                            isSelected: selectedPhases.contains(phase),
                            onTap: {
                                if selectedPhases.contains(phase) {
                                    selectedPhases.remove(phase)
                                } else {
                                    selectedPhases.insert(phase)
                                }
                            }
                        )
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - 备注区
    private var noteSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title: "备注（可选）", icon: "note.text")
            
            TextEditor(text: $note)
                .frame(minHeight: 80)
                .padding(8)
                .background(Color(.systemBackground))
                .cornerRadius(8)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - 操作按钮
    private var actionButtonsSection: some View {
        HStack(spacing: 16) {
            Button(action: { saveSubject() }) {
                Text("手动保存")
                    .font(.headline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
            }
            
            Button(action: { generateSmartPlan() }) {
                HStack {
                    Image(systemName: "wand.and.stars")
                    Text("智能生成计划")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .cornerRadius(12)
            }
        }
        .padding()
    }
    
    // MARK: - Section Header
    private func sectionHeader(title: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(.blue)
            
            Text(title)
                .font(.headline)
        }
    }
    
    // MARK: - 选择预设科目
    private func selectPreset(_ preset: PresetSubject) {
        code = preset.code
        name = preset.name
        difficulty = preset.difficulty
        fullScore = preset.fullScore
        selectedPreset = preset
        codeSearchText = ""
        nameSearchText = ""
        showCodeDropdown = false
        showNameDropdown = false
    }
    
    // MARK: - 自定义代码处理
    private func handleCustomCode(_ customCode: String) {
        code = customCode
        if let matched = PresetSubject.allPresets.first(where: { $0.code == customCode }) {
            name = matched.name
            fullScore = matched.fullScore
        }
        showCodeDropdown = false
        codeSearchText = ""
    }
    
    // MARK: - 自定义名称处理
    private func handleCustomName(_ customName: String) {
        name = customName
        if let matched = PresetSubject.allPresets.first(where: { $0.name == customName }) {
            code = matched.code
            fullScore = matched.fullScore
        }
        showNameDropdown = false
        nameSearchText = ""
    }
    
    // MARK: - 生成智能规划
    private func generateSmartPlan() {
        guard validateInput() else { return }
        
        // 创建临时科目用于计算
        let tempSubject = Subject(
            code: code,
            name: name,
            difficulty: difficulty,
            note: note,
            fullScore: fullScore,
            baseLevel: baseLevel,
            priority: priority,
            reviewPhases: Array(selectedPhases)
        )
        
        planPreview = PlanningService.calculateSingleSubjectPreview(
            subject: tempSubject,
            existingSubjects: existingSubjects,
            globalSettings: globalSettings
        )
        
        showPlanPreview = true
    }
    
    // MARK: - 验证输入
    private func validateInput() -> Bool {
        let trimmedCode = code.trimmingCharacters(in: .whitespaces)
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        
        if trimmedCode.isEmpty {
            validationMessage = "请选择或输入科目代码"
            showingValidationError = true
            return false
        }
        
        if trimmedName.isEmpty {
            validationMessage = "请选择或输入科目名称"
            showingValidationError = true
            return false
        }
        
        if selectedPhases.isEmpty {
            validationMessage = "请至少选择一个复习轮次"
            showingValidationError = true
            return false
        }
        
        return true
    }
    
    // MARK: - 直接保存
    private func saveSubject() {
        guard validateInput() else { return }
        
        if let subject = subject {
            updateSubject(subject)
        } else {
            createSubject()
        }
        
        try? modelContext.save()
        dismiss()
    }
    
    // MARK: - 带规划保存
    private func saveWithPlan() {
        if let subject = subject {
            updateSubject(subject)
            if let preview = planPreview {
                applyPlanToSubject(subject, preview)
            }
        } else {
            let newSubject = createSubject()
            if let preview = planPreview {
                applyPlanToSubject(newSubject, preview)
            }
        }
        
        try? modelContext.save()
        dismiss()
    }
    
    // MARK: - 更新科目
    private func updateSubject(_ subject: Subject) {
        subject.code = code.trimmingCharacters(in: .whitespaces)
        subject.name = name.trimmingCharacters(in: .whitespaces)
        subject.fullScore = fullScore
        subject.difficulty = difficulty
        subject.baseLevel = baseLevel
        subject.priority = priority
        subject.reviewPhases = Array(selectedPhases)
        subject.note = note.trimmingCharacters(in: .whitespaces)
    }
    
    // MARK: - 创建科目
    private func createSubject() -> Subject {
        let newSubject = Subject(
            code: code.trimmingCharacters(in: .whitespaces),
            name: name.trimmingCharacters(in: .whitespaces),
            difficulty: difficulty,
            note: note.trimmingCharacters(in: .whitespaces),
            fullScore: fullScore,
            baseLevel: baseLevel,
            priority: priority,
            reviewPhases: Array(selectedPhases)
        )
        modelContext.insert(newSubject)
        return newSubject
    }
    
    // MARK: - 应用规划
    private func applyPlanToSubject(_ subject: Subject, _ preview: SubjectPlanPreview) {
        subject.totalPlannedHours = preview.totalHours
        subject.foundationHours = preview.foundationHours
        subject.reinforcementHours = preview.reinforcementHours
        subject.sprintHours = preview.sprintHours
        subject.dailyRecommendedMinutes = preview.dailyMinutes
    }
}

// MARK: - 难度选择按钮
struct DifficultyButton: View {
    let difficulty: Difficulty
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Circle()
                    .fill(Color.difficulty(difficulty))
                    .frame(width: isSelected ? 24 : 20, height: isSelected ? 24 : 20)
                
                Text(difficulty.displayName)
                    .font(.caption)
                    .foregroundColor(isSelected ? .primary : .secondary)
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .background(isSelected ? Color.difficulty(difficulty).opacity(0.1) : Color.clear)
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 基础水平选择按钮
struct BaseLevelButton: View {
    let level: BaseLevel
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Image(systemName: iconName)
                    .font(.title3)
                    .foregroundColor(isSelected ? .blue : .gray)
                
                Text(level.displayName)
                    .font(.caption)
                    .foregroundColor(isSelected ? .primary : .secondary)
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .background(isSelected ? Color.blue.opacity(0.1) : Color.clear)
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
    
    private var iconName: String {
        switch level {
        case .zero: return "seedling"
        case .someFoundation: return "leaf.fill"
        case .proficient: return "tree.fill"
        }
    }
}

// MARK: - 优先级选择按钮
struct PriorityButton: View {
    let priority: SubjectPriority
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Image(systemName: iconName)
                    .font(.title3)
                    .foregroundColor(isSelected ? .blue : .gray)
                
                Text(priority.displayName)
                    .font(.caption2)
                    .foregroundColor(isSelected ? .primary : .secondary)
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 10)
            .background(isSelected ? Color.blue.opacity(0.1) : Color.clear)
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
    
    private var iconName: String {
        switch priority {
        case .core: return "star.fill"
        case .auxiliary: return "star.leadinghalf.filled"
        case .interview: return "star"
        }
    }
}

// MARK: - 复习轮次选择按钮
struct PhaseButton: View {
    let phase: ReviewPhase
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Image(systemName: phase.icon)
                    .font(.title3)
                    .foregroundColor(isSelected ? Color.blue : .gray)
                
                Text(phase.displayName)
                    .font(.caption)
                    .foregroundColor(isSelected ? .primary : .secondary)
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .background(isSelected ? Color.blue.opacity(0.1) : Color.clear)
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 搜索下拉组件（简化版）
struct SearchableDropdown: View {
    let placeholder: String
    @Binding var searchText: String
    let selectedValue: String
    @Binding var showDropdown: Bool
    let displayText: (PresetSubject) -> String
    let items: [PresetSubject]
    let groupedItems: [String: [PresetSubject]]
    let onSelect: (PresetSubject) -> Void
    let onCustomInput: (String) -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(selectedValue.isEmpty ? placeholder : selectedValue)
                    .foregroundColor(selectedValue.isEmpty ? .secondary : .primary)
                Spacer()
                Image(systemName: showDropdown ? "chevron.up" : "chevron.down")
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.tertiarySystemBackground))
            .cornerRadius(8)
            .onTapGesture { showDropdown.toggle() }
            
            if showDropdown {
                VStack(spacing: 0) {
                    TextField("搜索...", text: $searchText)
                        .textFieldStyle(.roundedBorder)
                        .padding(8)
                    
                    ScrollView {
                        LazyVStack(spacing: 4) {
                            ForEach(groupedItems.keys.sorted(), id: \.self) { category in
                                let categoryItems = groupedItems[category]?.filter { item in
                                    searchText.isEmpty || item.code.contains(searchText) || item.name.contains(searchText)
                                } ?? []
                                
                                if !categoryItems.isEmpty {
                                    Text(category)
                                        .font(.caption)
                                        .fontWeight(.bold)
                                        .foregroundColor(.secondary)
                                        .padding(.horizontal)
                                        .padding(.top, 8)
                                    
                                    ForEach(categoryItems) { preset in
                                        Button(action: { onSelect(preset) }) {
                                            HStack {
                                                Text("\(preset.code) - \(preset.name)")
                                                    .font(.subheadline)
                                                Spacer()
                                                if selectedValue == preset.code || selectedValue == preset.name {
                                                    Image(systemName: "checkmark")
                                                        .foregroundColor(.blue)
                                                }
                                            }
                                            .padding(.horizontal)
                                            .padding(.vertical, 6)
                                            .contentShape(Rectangle())
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                    }
                    .frame(maxHeight: 200)
                }
                .background(Color(.systemBackground))
                .cornerRadius(8)
                .shadow(radius: 2)
            }
        }
    }
}

// MARK: - 规划预览页
struct PlanPreviewView: View {
    let preview: SubjectPlanPreview
    let code: String
    let name: String
    let onConfirm: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // 核心数据卡片
                    coreDataCard
                    
                    // 分轮次规划
                    phaseBreakdown
                    
                    // 占比图表
                    proportionChart
                }
                .padding()
            }
            .navigationTitle("计划预览")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("调整参数") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("确认启用") {
                        onConfirm()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
    
    private var coreDataCard: some View {
        VStack(spacing: 16) {
            HStack {
                ZStack {
                    Circle()
                        .fill(Color.difficulty(preview.category == .math ? .hard : .medium).opacity(0.2))
                        .frame(width: 50, height: 50)
                    Text(code)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                }
                
                VStack(alignment: .leading) {
                    Text(name)
                        .font(.headline)
                    Text(preview.category.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
            
            HStack(spacing: 20) {
                DataItem(title: "总时长", value: preview.formattedTotalHours)
                DataItem(title: "每日推荐", value: preview.formattedDailyTime)
                DataItem(title: "权重占比", value: preview.weightPercentage)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    private var phaseBreakdown: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("分轮次规划")
                .font(.headline)
            
            VStack(spacing: 12) {
                PhaseRow(name: "基础轮", icon: "book.fill", hours: preview.formattedFoundationHours, color: .green)
                PhaseRow(name: "强化轮", icon: "hammer.fill", hours: preview.formattedReinforcementHours, color: .orange)
                PhaseRow(name: "冲刺轮", icon: "flag.checkered.fill", hours: preview.formattedSprintHours, color: .red)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    private var proportionChart: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("时长占比")
                .font(.headline)
            
            HStack(spacing: 8) {
                let total = preview.foundationHours + preview.reinforcementHours + preview.sprintHours
                if total > 0 {
                    ProportionBar(value: preview.foundationHours / total, color: .green, label: "基础轮")
                    ProportionBar(value: preview.reinforcementHours / total, color: .orange, label: "强化轮")
                    ProportionBar(value: preview.sprintHours / total, color: .red, label: "冲刺轮")
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

struct DataItem: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.headline)
                .foregroundColor(.blue)
        }
        .frame(maxWidth: .infinity)
    }
}

struct PhaseRow: View {
    let name: String
    let icon: String
    let hours: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(color)
            Text(name)
                .font(.subheadline)
            Spacer()
            Text(hours)
                .font(.subheadline)
                .fontWeight(.medium)
        }
        .padding(.vertical, 8)
    }
}

struct ProportionBar: View {
    let value: Double
    let color: Color
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 4)
                .fill(color)
                .frame(height: 40)
                .frame(maxWidth: .infinity)
                .opacity(value > 0 ? 1 : 0.3)
            
            Text(String(format: "%.0f%%", value * 100))
                .font(.caption2)
                .foregroundColor(.secondary)
            
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    SubjectFormView(subject: nil)
        .modelContainer(for: Subject.self, inMemory: true)
        .environmentObject(GlobalSettings())
}
