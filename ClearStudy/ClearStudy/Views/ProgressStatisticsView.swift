//
//  ProgressStatisticsView.swift
//  ClearStudy
//
//  进度统计页面 - 优化视觉效果
//

import SwiftUI
import SwiftData

struct ProgressStatisticsView: View {
    @EnvironmentObject private var globalSettings: GlobalSettings
    @Query(sort: \Subject.createdAt) private var subjects: [Subject]
    @Query(sort: \StudyPlan.studyDate) private var studyPlans: [StudyPlan]

    @State private var selectedTimeRange: TimeRange = .week
    @State private var animatedProgress: Double = 0

    private enum TimeRange: String, CaseIterable, Identifiable {
        case week = "本周"
        case month = "本月"
        case all = "全部"

        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // 考研倒计时大卡片
                    countdownSection

                    // 时间范围选择
                    timeRangePicker

                    // 总体统计卡片
                    overallStatsSection

                    // 科目学习时长占比
                    subjectTimeChartSection

                    // 近7天学习记录
                    recentRecordsSection

                    // 复习轮次进度
                    phaseProgressSection
                }
                .padding()
            }
            .navigationTitle("进度统计")
            .onAppear {
                withAnimation(.easeInOut(duration: 0.5)) {
                    animatedProgress = completionRateValue
                }
            }
        }
    }

    // MARK: - 考研倒计时
    private var countdownSection: some View {
        VStack(spacing: 12) {
            Text("距离考研还有")
                .font(.subheadline)
                .foregroundColor(.secondary)

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(globalSettings.daysUntilExam)")
                    .font(.system(size: 56, weight: .bold, design: .rounded))
                    .foregroundColor(.blue)
                    .contentTransition(.numericText())

                Text("天")
                    .font(.title2)
                    .foregroundColor(.secondary)
            }

            // 备考日期
            Text(formatDateRange())
                .font(.caption)
                .foregroundColor(.secondary)

            // 进度环
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 8)
                    .frame(width: 100, height: 100)

                Circle()
                    .trim(from: 0, to: daysProgress)
                    .stroke(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .frame(width: 100, height: 100)
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 2) {
                    Text(String(format: "%.0f%%", daysProgress * 100))
                        .font(.headline)
                        .foregroundColor(.blue)

                    Text("已备考")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.top, 10)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(
            LinearGradient(
                colors: [Color.blue.opacity(0.15), Color.purple.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
        .shadow(color: Color.blue.opacity(0.1), radius: 5, x: 0, y: 2)
    }

    // MARK: - 时间范围选择
    private var timeRangePicker: some View {
        Picker("时间范围", selection: $selectedTimeRange) {
            ForEach(TimeRange.allCases) { range in
                Text(range.rawValue).tag(range)
            }
        }
        .pickerStyle(.segmented)
    }

    // MARK: - 总体统计
    private var overallStatsSection: some View {
        HStack(spacing: 12) {
            StatCard(
                title: "总学习时长",
                value: calculateTotalStudyTime(),
                icon: "clock.fill",
                color: .blue,
                progress: studyTimeProgress
            )

            StatCard(
                title: "完成任务",
                value: "\(completedPlansCount)个",
                icon: "checkmark.circle.fill",
                color: .green,
                progress: Double(completedPlansCount) / max(Double(totalPlansCount), 1.0)
            )

            StatCard(
                title: "完成率",
                value: completionRate,
                icon: "chart.pie.fill",
                color: .orange,
                progress: animatedProgress
            )
        }
    }

    // MARK: - 科目学习时长图表
    private var subjectTimeChartSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("科目学习时长")
                    .font(.headline)
                    .foregroundColor(.secondary)

                Spacer()

                if !subjects.isEmpty {
                    Text("共\(subjects.count)科")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            if subjects.isEmpty {
                emptyChartView
            } else {
                VStack(spacing: 10) {
                    ForEach(subjects.sorted { $0.totalStudyTime > $1.totalStudyTime }) { subject in
                        SubjectTimeBar(
                            subject: subject,
                            totalStudyTime: filteredTotalStudyTime,
                            showAnimation: true
                        )
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }

    // MARK: - 空图表视图
    private var emptyChartView: some View {
        VStack(spacing: 10) {
            Image(systemName: "chart.bar.xaxis")
                .font(.largeTitle)
                .foregroundColor(.gray)

            Text("暂无学习数据")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Text("添加科目后开始记录学习进度")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }

    // MARK: - 近7天学习记录
    private var recentRecordsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("近7天学习记录")
                    .font(.headline)
                    .foregroundColor(.secondary)

                Spacer()

                Text("累计\(formatDuration(filteredTotalStudyTime))")
                    .font(.caption)
                    .foregroundColor(.blue)
            }

            VStack(spacing: 8) {
                ForEach(last7Days, id: \.self) { date in
                    DailyStudyRow(
                        date: date,
                        plans: plansForDate(date),
                        totalDuration: totalDurationForDate(date),
                        isToday: date.isToday
                    )
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }

    // MARK: - 复习轮次进度
    private var phaseProgressSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("复习轮次进度")
                .font(.headline)
                .foregroundColor(.secondary)

            VStack(spacing: 12) {
                PhaseProgressRow(
                    phase: .foundation,
                    days: globalSettings.foundationDays,
                    totalDays: globalSettings.totalStudyDays,
                    currentPhase: currentPhase
                )

                PhaseProgressRow(
                    phase: .reinforcement,
                    days: globalSettings.reinforcementDays,
                    totalDays: globalSettings.totalStudyDays,
                    currentPhase: currentPhase
                )

                PhaseProgressRow(
                    phase: .sprint,
                    days: globalSettings.sprintDays,
                    totalDays: globalSettings.totalStudyDays,
                    currentPhase: currentPhase
                )
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }

    // MARK: - 计算属性

    private var filteredPlans: [StudyPlan] {
        let calendar = Calendar.current
        let now = Date()

        switch selectedTimeRange {
        case .week:
            let weekAgo = calendar.date(byAdding: .day, value: -7, to: now) ?? now
            return studyPlans.filter { $0.studyDate >= weekAgo }
        case .month:
            let monthAgo = calendar.date(byAdding: .month, value: -1, to: now) ?? now
            return studyPlans.filter { $0.studyDate >= monthAgo }
        case .all:
            return studyPlans
        }
    }

    private var filteredTotalStudyTime: TimeInterval {
        let completedPlans = filteredPlans.filter { $0.isCompleted }
        return completedPlans.reduce(0) { $0 + $1.duration }
    }

    private func calculateTotalStudyTime() -> String {
        let total = subjects.reduce(0.0) { $0 + $1.totalStudyTime }
        return formatDuration(total)
    }

    private var completedPlansCount: Int {
        filteredPlans.filter { $0.isCompleted }.count
    }

    private var totalPlansCount: Int {
        filteredPlans.count
    }

    private var completionRateValue: Double {
        guard !filteredPlans.isEmpty else { return 0 }
        return Double(completedPlansCount) / Double(filteredPlans.count)
    }

    private var completionRate: String {
        String(format: "%.0f%%", completionRateValue * 100)
    }

    private var studyTimeProgress: Double {
        let totalPlannedHours = subjects.reduce(0.0) { $0 + $1.totalPlannedHours }
        let totalActualHours = subjects.reduce(0.0) { $0 + $1.totalStudyTime } / 3600
        guard totalPlannedHours > 0 else { return 0 }
        return min(totalActualHours / totalPlannedHours, 1.0)
    }

    private var daysProgress: Double {
        let totalDays = globalSettings.totalStudyDays
        let remainingDays = globalSettings.daysUntilExam
        guard totalDays > 0 else { return 0 }
        return Double(totalDays - remainingDays) / Double(totalDays)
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

    private var last7Days: [Date] {
        let calendar = Calendar.current
        return (0..<7).reversed().compactMap { dayOffset in
            calendar.date(byAdding: .day, value: -dayOffset, to: Date())
        }
    }

    private func plansForDate(_ date: Date) -> [StudyPlan] {
        studyPlans.filter { $0.studyDate.isSameDay(as: date) }
    }

    private func totalDurationForDate(_ date: Date) -> TimeInterval {
        let plans = plansForDate(date).filter { $0.isCompleted }
        return plans.reduce(0) { $0 + $1.duration }
    }

    private func formatDateRange() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月dd日"
        return "\(formatter.string(from: globalSettings.startDate)) - \(formatter.string(from: globalSettings.examDate))"
    }

    private func formatDuration(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        if hours > 0 {
            return "\(hours)时\(minutes)分"
        }
        return "\(minutes)分钟"
    }
}

// MARK: - 统计卡片（带进度）
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let progress: Double

    @State private var animatedProgress: Double = 0

    var body: some View {
        VStack(spacing: 8) {
            // 进度环
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 3)
                    .frame(width: 44, height: 44)

                Circle()
                    .trim(from: 0, to: animatedProgress)
                    .stroke(color, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: 44, height: 44)
                    .rotationEffect(.degrees(-90))

                Image(systemName: icon)
                    .font(.caption)
                    .foregroundColor(color)
            }

            Text(value)
                .font(.headline)
                .foregroundColor(.primary)

            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.6).delay(0.1)) {
                animatedProgress = progress
            }
        }
    }
}

// MARK: - 科目时长柱状条（带动画）
struct SubjectTimeBar: View {
    let subject: Subject
    let totalStudyTime: TimeInterval
    let showAnimation: Bool

    @State private var animatedWidth: Double = 0

    private var percentage: Double {
        guard totalStudyTime > 0 else { return 0 }
        return subject.totalStudyTime / totalStudyTime
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                ZStack {
                    Circle()
                        .fill(Color.difficulty(subject.difficulty).opacity(0.2))
                        .frame(width: 28, height: 28)

                    Text(subject.code)
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(Color.difficulty(subject.difficulty))
                }

                Text(subject.name)
                    .font(.subheadline)

                Spacer()

                Text(subject.formattedStudyTime)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(.systemGray5))

                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [Color.difficulty(subject.difficulty), Color.difficulty(subject.difficulty).opacity(0.7)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: showAnimation ? animatedWidth : geometry.size.width * min(percentage, 1.0))
                }
            }
            .frame(height: 8)
        }
        .onAppear {
            if showAnimation {
                withAnimation(.easeInOut(duration: 0.5).delay(0.2)) {
                    animatedWidth = percentage * 200 // 使用固定最大宽度
                }
            }
        }
    }
}

// MARK: - 每日学习记录行
struct DailyStudyRow: View {
    let date: Date
    let plans: [StudyPlan]
    let totalDuration: TimeInterval
    let isToday: Bool

    private var completedCount: Int {
        plans.filter { $0.isCompleted }.count
    }

    private var formattedDate: String {
        if isToday {
            return "今天"
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd"
        return formatter.string(from: date)
    }

    private var weekday: String {
        if isToday {
            return ""
        }
        return date.formattedWeekday
    }

    var body: some View {
        HStack(spacing: 12) {
            // 日期标记
            VStack(alignment: .center, spacing: 2) {
                Text(formattedDate)
                    .font(.subheadline)
                    .fontWeight(isToday ? .bold : .medium)
                    .foregroundColor(isToday ? .blue : .primary)

                if !isToday {
                    Text(weekday)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: 50)
            .padding(.vertical, 4)
            .background(isToday ? Color.blue.opacity(0.1) : Color.clear)
            .cornerRadius(6)

            // 进度
            VStack(alignment: .leading, spacing: 4) {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color(.systemGray5))

                        RoundedRectangle(cornerRadius: 3)
                            .fill(progressColor)
                            .frame(width: geometry.size.width * progressRatio)
                    }
                }
                .frame(height: 6)

                HStack {
                    Text(formatDuration(totalDuration))
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Spacer()

                    if plans.isEmpty {
                        Text("无计划")
                            .font(.caption)
                            .foregroundColor(.gray)
                    } else {
                        Text("\(completedCount)/\(plans.count)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }

    private var progressRatio: Double {
        guard !plans.isEmpty else { return 0 }
        return Double(completedCount) / Double(plans.count)
    }

    private var progressColor: Color {
        if progressRatio >= 1.0 {
            return .green
        } else if progressRatio >= 0.5 {
            return .blue
        } else if progressRatio > 0 {
            return .orange
        } else {
            return .gray.opacity(0.3)
        }
    }

    private func formatDuration(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        if hours > 0 {
            return "\(hours)时\(minutes)分"
        }
        return "\(minutes)分钟"
    }
}

// MARK: - 复习轮次进度行
struct PhaseProgressRow: View {
    let phase: ReviewPhase
    let days: Int
    let totalDays: Int
    let currentPhase: ReviewPhase

    private var progress: Double {
        guard totalDays > 0 else { return 0 }
        return Double(days) / Double(totalDays)
    }

    private var isActive: Bool {
        phase == currentPhase
    }

    private var phaseColor: Color {
        switch phase {
        case .foundation: return .green
        case .reinforcement: return .orange
        case .sprint: return .red
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            // 图标
            ZStack {
                Circle()
                    .fill(isActive ? phaseColor.opacity(0.2) : Color.gray.opacity(0.1))
                    .frame(width: 36, height: 36)

                Image(systemName: phase.icon)
                    .font(.caption)
                    .foregroundColor(isActive ? phaseColor : .gray)
            }

            // 信息
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(phase.displayName)
                        .font(.subheadline)
                        .fontWeight(.medium)

                    if isActive {
                        Text("当前")
                            .font(.caption2)
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(phaseColor)
                            .cornerRadius(4)
                    }
                }

                Text("\(days)天 · \(String(format: "%.0f%%", progress * 100))占比")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            // 进度条
            VStack(alignment: .trailing, spacing: 2) {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color(.systemGray5))

                        RoundedRectangle(cornerRadius: 3)
                            .fill(isActive ? phaseColor : Color.gray)
                            .frame(width: geometry.size.width * progress)
                    }
                }
                .frame(height: 6)
                .frame(width: 60)
            }
        }
        .padding(.vertical, 6)
    }
}

#Preview {
    ProgressStatisticsView()
        .modelContainer(for: [Subject.self, StudyPlan.self], inMemory: true)
        .environmentObject(GlobalSettings())
}