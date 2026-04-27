//
//  OnboardingView.swift
//  ClearStudy
//
//  首次启动全局属性采集引导页 - 3步极简配置流程
//

import SwiftUI

struct OnboardingView: View {
    @ObservedObject var globalSettings: GlobalSettings
    @State private var currentStep = 0

    private let totalSteps = 3

    var body: some View {
        VStack(spacing: 0) {
            // 顶部进度指示器
            progressIndicator

            // 内容区域
            ScrollView {
                VStack(spacing: 30) {
                    stepContent
                }
                .padding()
            }

            // 底部操作按钮
            bottomButtons
        }
        .background(Color(.systemBackground))
    }
    
    // MARK: - 进度指示器
    private var progressIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<totalSteps, id: \.self) { step in
                RoundedRectangle(cornerRadius: 4)
                    .fill(step <= currentStep ? Color.blue : Color.gray.opacity(0.3))
                    .frame(height: 4)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 40)
        .padding(.top, 20)
        .padding(.bottom, 10)
    }
    
    // MARK: - 步骤内容
    @ViewBuilder
    private var stepContent: some View {
        switch currentStep {
        case 0:
            Step1PreparationTypeView(globalSettings: globalSettings)
        case 1:
            Step2TimeSettingsView(globalSettings: globalSettings)
        case 2:
            Step3StudyScheduleView(globalSettings: globalSettings)
        default:
            EmptyView()
        }
    }
    
    // MARK: - 底部按钮
    private var bottomButtons: some View {
        HStack(spacing: 20) {
            // 上一步按钮
            if currentStep > 0 {
                Button(action: {
                    withAnimation {
                        currentStep -= 1
                    }
                }) {
                    Text("上一步")
                        .font(.headline)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                }
            }
            
            // 下一步/完成按钮
            Button(action: handleNextStep) {
                Text(currentStep == totalSteps - 1 ? "完成配置" : "下一步")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 30)
    }
    
    // MARK: - 处理下一步
    private func handleNextStep() {
        if currentStep == totalSteps - 1 {
            // 完成配置
            withAnimation {
                globalSettings.hasCompletedSetup = true
            }
        } else {
            withAnimation {
                currentStep += 1
            }
        }
    }
}

// MARK: - 步骤1：备考类型选择
struct Step1PreparationTypeView: View {
    @ObservedObject var globalSettings: GlobalSettings

    @State private var selectedType: PreparationType = .atSchool

    var body: some View {
        VStack(spacing: 30) {
            // 标题
            VStack(spacing: 12) {
                Image(systemName: "person.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.blue)

                Text("选择您的备考类型")
                    .font(.title)
                    .fontWeight(.bold)

                Text("我们将根据您的备考类型推荐合适的学习时长")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }

            // 选项按钮
            VStack(spacing: 16) {
                ForEach(PreparationType.allCases) { type in
                    PreparationTypeButton(
                        type: type,
                        isSelected: selectedType == type,
                        onTap: {
                            withAnimation {
                                selectedType = type
                            }
                            globalSettings.updatePreparationType(type)
                        }
                    )
                }
            }
        }
        .onAppear {
            // 从已保存的设置中初始化选中状态
            selectedType = globalSettings.preparationType
        }
    }
}

// MARK: - 备考类型选择按钮
struct PreparationTypeButton: View {
    let type: PreparationType
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // 图标
                ZStack {
                    Circle()
                        .fill(isSelected ? Color.blue : Color.gray.opacity(0.2))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: iconName)
                        .font(.title2)
                        .foregroundColor(isSelected ? .white : .gray)
                }
                
                // 文字
                VStack(alignment: .leading, spacing: 4) {
                    Text(type.rawValue)
                        .font(.headline)
                        .foregroundColor(isSelected ? .primary : .secondary)
                    
                    Text(type.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // 选中标识
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
            .padding()
            .background(isSelected ? Color.blue.opacity(0.1) : Color(.secondarySystemBackground))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
    
    private var iconName: String {
        switch type {
        case .fullTime: return "sun.max.fill"
        case .partTime: return "briefcase.fill"
        case .atSchool: return "graduationcap.fill"
        }
    }
}

// MARK: - 步骤2：时间设置
struct Step2TimeSettingsView: View {
    @ObservedObject var globalSettings: GlobalSettings
    
    @State private var dailyHours: Double = 5
    @State private var startDate = Date()
    @State private var examDate = Date()
    
    var body: some View {
        VStack(spacing: 30) {
            // 标题
            VStack(spacing: 12) {
                Image(systemName: "clock.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.blue)
                
                Text("设置学习时间")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("规划您的每日学习时长和备考周期")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            // 每日学习时长
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("每日可学习时长")
                        .font(.headline)
                    
                    Spacer()
                    
                    Text(String(format: "%.1f小时", dailyHours))
                        .font(.headline)
                        .foregroundColor(.blue)
                }
                
                Slider(value: $dailyHours, in: 1...12, step: 0.5)
                    .accentColor(.blue)
                    .onChange(of: dailyHours) { _, newValue in
                        globalSettings.dailyTotalHours = newValue
                    }
                
                Text("推荐：\(globalSettings.preparationType.recommendedDailyHours)小时")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
            
            // 备考周期
            VStack(alignment: .leading, spacing: 16) {
                Text("备考周期")
                    .font(.headline)
                
                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("开始复习日期")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        DatePicker("", selection: $startDate, displayedComponents: .date)
                            .labelsHidden()
                            .onChange(of: startDate) { _, newValue in
                                globalSettings.startDate = newValue
                            }
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 8) {
                        Text("考研初试日期")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        DatePicker("", selection: $examDate, in: startDate..., displayedComponents: .date)
                            .labelsHidden()
                            .onChange(of: examDate) { _, newValue in
                                globalSettings.examDate = newValue
                            }
                    }
                }
                
                // 计算显示
                HStack {
                    Image(systemName: "calendar.badge.clock")
                        .foregroundColor(.blue)
                    
                    Text("备考周期：\(calculateDays())天")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
        .onAppear {
            dailyHours = globalSettings.dailyTotalHours
            startDate = globalSettings.startDate
            examDate = globalSettings.examDate
        }
    }
    
    private func calculateDays() -> Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: startDate, to: examDate)
        return max(components.day ?? 0, 0)
    }
}

// MARK: - 步骤3：学习时段与周规则
struct Step3StudyScheduleView: View {
    @ObservedObject var globalSettings: GlobalSettings
    
    @State private var selectedSlots: Set<StudyTimeSlot> = Set(StudyTimeSlot.allCases)
    @State private var weeklyRule: WeeklyStudyRule = .allWeek
    
    var body: some View {
        VStack(spacing: 30) {
            // 标题
            VStack(spacing: 12) {
                Image(systemName: "calendar")
                    .font(.system(size: 50))
                    .foregroundColor(.blue)
                
                Text("学习时段设置")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("选择您方便学习的时间段和周学习节奏")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            // 可学习时间段
            VStack(alignment: .leading, spacing: 16) {
                Text("可学习时间段")
                    .font(.headline)
                
                HStack(spacing: 12) {
                    ForEach(StudyTimeSlot.allCases) { slot in
                        TimeSlotButton(
                            slot: slot,
                            isSelected: selectedSlots.contains(slot),
                            onTap: {
                                if selectedSlots.contains(slot) {
                                    selectedSlots.remove(slot)
                                } else {
                                    selectedSlots.insert(slot)
                                }
                                globalSettings.availableTimeSlots = Array(selectedSlots)
                            }
                        )
                    }
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
            
            // 周学习规则
            VStack(alignment: .leading, spacing: 16) {
                Text("周学习规则")
                    .font(.headline)
                
                VStack(spacing: 12) {
                    ForEach(WeeklyStudyRule.allCases) { rule in
                        WeeklyRuleButton(
                            rule: rule,
                            isSelected: weeklyRule == rule,
                            onTap: {
                                weeklyRule = rule
                                globalSettings.weeklyStudyRule = rule
                            }
                        )
                    }
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
            
            // 提示信息
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.orange)
                
                Text("您可以在「个人设置」中随时修改这些配置")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .onAppear {
            selectedSlots = Set(globalSettings.availableTimeSlots)
            weeklyRule = globalSettings.weeklyStudyRule
        }
    }
}

// MARK: - 时间段选择按钮
struct TimeSlotButton: View {
    let slot: StudyTimeSlot
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(isSelected ? Color.blue.opacity(0.2) : Color.gray.opacity(0.1))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: slot.icon)
                        .font(.title2)
                        .foregroundColor(isSelected ? .blue : .gray)
                }
                
                Text(slot.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(isSelected ? .primary : .secondary)
                
                Text(slot.timeRange)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(isSelected ? Color.blue.opacity(0.1) : Color.clear)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 周学习规则选择按钮
struct WeeklyRuleButton: View {
    let rule: WeeklyStudyRule
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isSelected ? Color.blue : Color.gray.opacity(0.2))
                        .frame(width: 30, height: 30)
                    
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(.caption)
                            .foregroundColor(.white)
                    }
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(rule.rawValue)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(isSelected ? .primary : .secondary)
                    
                    Text(rule.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            .padding()
            .background(isSelected ? Color.blue.opacity(0.1) : Color.clear)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    OnboardingView(globalSettings: GlobalSettings())
}