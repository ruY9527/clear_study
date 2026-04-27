//
//  TimePlanningView.swift
//  ClearStudy
//
//  时间规划页面 - 整合智能规划功能，支持书籍级别细分
//

import SwiftUI
import SwiftData

struct TimePlanningView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var globalSettings: GlobalSettings
    @Query(sort: \Subject.createdAt) private var subjects: [Subject]
    @Query(sort: \StudyPlan.startTime) private var studyPlans: [StudyPlan]
    @Query(sort: \Book.order) private var allBooks: [Book]

    @State private var selectedDate = Date()
    @State private var showingAddPlan = false
    @State private var showingRecalculateAlert = false
    @State private var expandedSubjects: Set<UUID> = []

    var body: some View {
        NavigationStack {
            Group {
                if subjects.isEmpty {
                    emptyStateView
                } else {
                    planContentView
                }
            }
            .navigationTitle("时间规划")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddPlan = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .disabled(subjects.isEmpty)
                }
            }
            .sheet(isPresented: $showingAddPlan) {
                AddPlanView(subjects: subjects, selectedDate: selectedDate)
            }
            .alert("重新计算", isPresented: $showingRecalculateAlert) {
                Button("取消", role: .cancel) {}
                Button("确认") {
                    recalculateAllPlans()
                }
            } message: {
                Text("将根据当前科目和书籍设置重新计算所有学习计划。")
            }
        }
    }

    // MARK: - 空状态视图
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 60))
                .foregroundColor(.gray)

            Text("暂无科目")
                .font(.title2)
                .foregroundColor(.secondary)

            Text("请先在「科目管理」中添加考研科目")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - 规划内容视图
    private var planContentView: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 备考概览卡片
                overviewCard

                // 日期选择
                datePickerSection

                // 每日智能分配（含书籍细分）
                dailyAllocationSection

                // 今日计划列表
                todayPlansSection
            }
            .padding()
        }
    }

    // MARK: - 备考概览卡片
    private var overviewCard: some View {
        VStack(spacing: 16) {
            // 考研倒计时
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("距离考研")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text("\(globalSettings.daysUntilExam)")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.blue)

                        Text("天")
                            .font(.title3)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("总备考时长")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Text(String(format: "%.0f小时", globalSettings.totalStudyHoursPool))
                        .font(.headline)
                        .foregroundColor(.blue)
                }
            }

            Divider()

            // 当前轮次指示
            HStack(spacing: 12) {
                CurrentPhaseIndicator(
                    phase: currentPhase,
                    days: currentPhaseDays,
                    isActive: true
                )
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.05)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
    }

    // MARK: - 日期选择
    private var datePickerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("选择日期")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Text(formattedSelectedDate)
                    .font(.headline)
            }

            Spacer()

            DatePicker(
                "",
                selection: $selectedDate,
                in: globalSettings.startDate...globalSettings.examDate,
                displayedComponents: .date
            )
            .labelsHidden()
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }

    // MARK: - 每日智能分配（含书籍细分）
    private var dailyAllocationSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("今日智能分配")
                    .font(.headline)

                Spacer()

                Button(action: { showingRecalculateAlert = true }) {
                    Image(systemName: "arrow.clockwise")
                        .foregroundColor(.blue)
                }
            }

            if subjects.isEmpty {
                Text("暂无科目数据")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            } else {
                ForEach(subjects.sorted { $0.dailyRecommendedMinutes > $1.dailyRecommendedMinutes }) { subject in
                    SubjectBookAllocationView(
                        subject: subject,
                        books: booksForSubject(subject.id),
                        isExpanded: expandedSubjects.contains(subject.id),
                        currentPhase: currentPhase,
                        onToggle: {
                            if expandedSubjects.contains(subject.id) {
                                expandedSubjects.remove(subject.id)
                            } else {
                                expandedSubjects.insert(subject.id)
                            }
                        }
                    )
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }

    // MARK: - 今日计划列表
    private var todayPlansSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("今日计划")
                    .font(.headline)
                    .foregroundColor(.secondary)

                Spacer()

                Text("\(todayPlans.count) 个任务")
                    .font(.caption)
                    .foregroundColor(.secondary)

                if completedTodayCount > 0 {
                    Text("已完成 \(completedTodayCount)")
                        .font(.caption)
                        .foregroundColor(.green)
                }
            }

            if todayPlans.isEmpty {
                emptyPlansView
            } else {
                ForEach(todayPlans) { plan in
                    PlanRowView(plan: plan, subjects: subjects)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }

    // MARK: - 空计划视图
    private var emptyPlansView: some View {
        VStack(spacing: 10) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.largeTitle)
                .foregroundColor(.gray)

            Text("暂无学习计划")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Text("点击右上角 + 添加学习计划")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }

    // MARK: - 计算属性

    private var formattedSelectedDate: String {
        if selectedDate.isToday {
            return "今天"
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "MM月dd日 EEEE"
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: selectedDate)
    }

    private var todayPlans: [StudyPlan] {
        studyPlans.filter { $0.studyDate.isSameDay(as: selectedDate) }
            .sorted { $0.startTime < $1.startTime }
    }

    private var completedTodayCount: Int {
        todayPlans.filter { $0.isCompleted }.count
    }

    private var currentPhase: ReviewPhase {
        let now = Date()
        if now < globalSettings.foundationPhaseEndDate {
            return .foundation
        } else if now < globalSettings.reinforcementPhaseEndDate {
            return .reinforcement
        } else {
            return .sprint
        }
    }

    private var currentPhaseDays: Int {
        switch currentPhase {
        case .foundation:
            return globalSettings.foundationDays
        case .reinforcement:
            return globalSettings.reinforcementDays
        case .sprint:
            return globalSettings.sprintDays
        }
    }

    private func booksForSubject(_ subjectId: UUID) -> [Book] {
        allBooks.filter { $0.subjectId == subjectId }
    }

    // MARK: - 重新计算所有计划
    private func recalculateAllPlans() {
        PlanningService.calculateAllSubjects(
            subjects: subjects,
            globalSettings: globalSettings
        )
        
        // 计算书籍级别规划
        for subject in subjects {
            let books = booksForSubject(subject.id)
            PlanningService.calculateBooksPlan(
                books: books,
                subject: subject,
                globalSettings: globalSettings
            )
        }
        
        try? modelContext.save()
    }
}

// MARK: - 科目书籍分配视图
struct SubjectBookAllocationView: View {
    let subject: Subject
    let books: [Book]
    let isExpanded: Bool
    let currentPhase: ReviewPhase
    let onToggle: () -> Void

    private var totalBookHours: Double {
        books.reduce(0) { $0 + $1.estimatedHours }
    }

    private var relevantBooks: [Book] {
        books.filter { $0.reviewPhases.contains(currentPhase) }
    }

    private var todayBookPlan: [(book: Book, minutes: Int)] {
        PlanningService.getTodayRecommendedBooks(
            books: books,
            subjectDailyMinutes: subject.dailyRecommendedMinutes,
            currentPhase: currentPhase
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            // 科目总览行
            Button(action: onToggle) {
                HStack(spacing: 12) {
                    // 科目图标
                    ZStack {
                        Circle()
                            .fill(Color.difficulty(subject.difficulty).opacity(0.2))
                            .frame(width: 36, height: 36)

                        Text(subject.code)
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(Color.difficulty(subject.difficulty))
                    }

                    // 科目信息
                    VStack(alignment: .leading, spacing: 2) {
                        Text(subject.name)
                            .font(.subheadline)
                            .fontWeight(.medium)

                        HStack(spacing: 6) {
                            Text("今日推荐")
                                .font(.caption2)
                                .foregroundColor(.secondary)

                            if !books.isEmpty {
                                Text("\(books.count)本书")
                                    .font(.caption2)
                                    .foregroundColor(.purple)
                            }
                        }
                    }

                    Spacer()

                    // 推荐时长
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(subject.formattedDailyTime)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.blue)

                        if subject.totalPlannedHours > 0 {
                            Text("总计\(subject.formattedTotalHours)")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }

                    // 展开/收起指示
                    if !books.isEmpty {
                        Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 10)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            // 书籍细分列表（展开时显示）
            if isExpanded && !books.isEmpty {
                VStack(spacing: 8) {
                    Divider()
                        .padding(.leading, 48)

                    ForEach(todayBookPlan, id: \.book.id) { item in
                        BookAllocationRow(
                            book: item.book,
                            minutes: item.minutes,
                            currentPhase: currentPhase
                        )
                    }

                    // 如果没有书籍参与当前轮次
                    if todayBookPlan.isEmpty {
                        HStack {
                            Text("当前轮次暂无书籍任务")
                                .font(.caption)
                                .foregroundColor(.secondary)

                            Spacer()
                        }
                        .padding(.vertical, 8)
                    }
                }
                .padding(.bottom, 8)
            }
        }
    }
}

// MARK: - 书籍分配行视图
struct BookAllocationRow: View {
    let book: Book
    let minutes: Int
    let currentPhase: ReviewPhase

    private var formattedMinutes: String {
        if minutes >= 60 {
            let hours = minutes / 60
            let mins = minutes % 60
            if mins > 0 {
                return "\(hours)时\(mins)分"
            }
            return "\(hours)小时"
        }
        return "\(minutes)分钟"
    }

    private var priorityColor: Color {
        switch book.priority {
        case .core: return .red
        case .normal: return .blue
        case .reference: return .gray
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            // 优先级指示
            Circle()
                .fill(priorityColor)
                .frame(width: 6, height: 6)

            // 书籍名称
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(book.name)
                        .font(.caption)
                        .foregroundColor(.primary)

                    if book.isCustom {
                        Image(systemName: "pencil")
                            .font(.caption2)
                            .foregroundColor(.orange)
                    }
                }

                Text(book.status.displayName)
                    .font(.caption2)
                    .foregroundColor(book.status.color)
            }

            Spacer()

            // 今日时长
            Text(formattedMinutes)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.blue)

            // 进度
            if book.progress > 0 {
                Text(book.progressText)
                    .font(.caption2)
                    .foregroundColor(book.progress >= 1.0 ? .green : .secondary)
            }
        }
        .padding(.vertical, 6)
        .padding(.leading, 48)
    }
}

// MARK: - 当前轮次指示器
struct CurrentPhaseIndicator: View {
    let phase: ReviewPhase
    let days: Int
    let isActive: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: phase.icon)
                .foregroundColor(isActive ? phaseColor : .gray)

            VStack(alignment: .leading, spacing: 2) {
                Text(phase.displayName)
                    .font(.caption)
                    .fontWeight(.medium)

                Text("剩余\(days)天")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isActive ? phaseColor.opacity(0.15) : Color.gray.opacity(0.1))
            .cornerRadius(8)
        }
    }

    private var phaseColor: Color {
        switch phase {
        case .foundation: return .green
        case .reinforcement: return .orange
        case .sprint: return .red
        }
    }
}

// MARK: - 计划行视图
struct PlanRowView: View {
    @Environment(\.modelContext) private var modelContext
    let plan: StudyPlan
    let subjects: [Subject]

    @State private var isAnimating = false

    var subject: Subject? {
        subjects.first { $0.id == plan.subjectId }
    }

    var body: some View {
        HStack(spacing: 12) {
            // 完成状态按钮
            Button(action: toggleCompletion) {
                ZStack {
                    Circle()
                        .stroke(plan.isCompleted ? Color.green : Color.gray, lineWidth: 2)
                        .frame(width: 24, height: 24)

                    if plan.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
                .scaleEffect(isAnimating ? 1.2 : 1.0)
                .animation(.spring(response: 0.3), value: isAnimating)
            }

            // 时间信息
            VStack(alignment: .leading, spacing: 2) {
                Text(plan.formattedTimeRange)
                    .font(.subheadline)
                    .fontWeight(.medium)

                Text(plan.formattedDuration)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(width: 80, alignment: .leading)

            // 科目信息
            VStack(alignment: .leading, spacing: 2) {
                Text(subject?.name ?? "未知科目")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(plan.isCompleted ? .secondary : .primary)
                    .strikethrough(plan.isCompleted, color: .secondary)

                if let subject = subject {
                    Text(subject.code)
                        .font(.caption)
                        .foregroundColor(Color.difficulty(subject.difficulty))
                }
            }

            Spacer()

            // 难度指示
            if let subject = subject {
                Circle()
                    .fill(Color.difficulty(subject.difficulty))
                    .frame(width: 8, height: 8)
            }
        }
        .padding()
        .background(plan.isCompleted ? Color(.systemGray5) : Color(.systemBackground))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(subject != nil ? Color.difficulty(subject!.difficulty).opacity(0.3) : Color.clear, lineWidth: 1)
        )
    }

    private func toggleCompletion() {
        isAnimating = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            plan.isCompleted.toggle()

            // 更新科目累计学习时间
            if plan.isCompleted, let subject = subject {
                subject.totalStudyTime += plan.duration
            } else if !plan.isCompleted, let subject = subject {
                subject.totalStudyTime -= plan.duration
            }

            try? modelContext.save()
            isAnimating = false
        }
    }
}

#Preview {
    TimePlanningView()
        .modelContainer(for: [Subject.self, StudyPlan.self, Book.self], inMemory: true)
        .environmentObject(GlobalSettings())
}