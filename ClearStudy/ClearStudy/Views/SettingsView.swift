//
//  SettingsView.swift
//  ClearStudy
//
//  个人设置页面
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var settings: UserSettings
    @Query private var subjects: [Subject]
    @Query private var studyPlans: [StudyPlan]
    
    @State private var showingClearDataAlert = false
    @State private var showingExamDatePicker = false
    
    var body: some View {
        NavigationStack {
            List {
                // 考研设置
                Section(header: Text("考研设置")) {
                    HStack {
                        Text("考研日期")
                        Spacer()
                        Text(settings.examDate.formattedChinese)
                            .foregroundColor(.secondary)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        showingExamDatePicker = true
                    }
                    .sheet(isPresented: $showingExamDatePicker) {
                        ExamDatePickerView(settings: settings)
                    }
                    
                    HStack {
                        Text("每日学习时长")
                        Spacer()
                        Text(settings.formattedDailyStudyTime)
                            .foregroundColor(.secondary)
                    }
                }
                
                // 学习时段设置
                Section(header: Text("学习时段")) {
                    TimeSlotRow(title: "上午", startHour: $settings.morningStartHour, endHour: $settings.morningEndHour)
                    TimeSlotRow(title: "下午", startHour: $settings.afternoonStartHour, endHour: $settings.afternoonEndHour)
                    TimeSlotRow(title: "晚上", startHour: $settings.eveningStartHour, endHour: $settings.eveningEndHour)
                }
                
                // 提醒设置
                Section(header: Text("提醒设置")) {
                    Toggle("开启学习提醒", isOn: $settings.reminderEnabled)
                    
                    if settings.reminderEnabled {
                        Stepper("提前 \(settings.reminderMinutesBefore) 分钟提醒", value: $settings.reminderMinutesBefore, in: 5...60, step: 5)
                    }
                }
                
                // 显示设置
                Section(header: Text("显示设置")) {
                    Toggle("深色模式", isOn: $settings.isDarkMode)
                }
                
                // 数据管理
                Section(header: Text("数据管理")) {
                    HStack {
                        Text("科目数量")
                        Spacer()
                        Text("\(subjects.count) 个")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("学习计划")
                        Spacer()
                        Text("\(studyPlans.count) 个")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("总学习时长")
                        Spacer()
                        Text(settings.formattedTotalStudyTime)
                            .foregroundColor(.secondary)
                    }
                    
                    Button(action: { showingClearDataAlert = true }) {
                        HStack {
                            Spacer()
                            Text("清空所有数据")
                                .foregroundColor(.red)
                            Spacer()
                        }
                    }
                }
                
                // 关于
                Section(header: Text("关于")) {
                    HStack {
                        Text("版本")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("开发者")
                        Spacer()
                        Text("ClearStudy Team")
                            .foregroundColor(.secondary)
                    }
                    
                    Link(destination: URL(string: "https://github.com")!) {
                        HStack {
                            Text("开源许可")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("个人设置")
            .alert("确认清空数据", isPresented: $showingClearDataAlert) {
                Button("取消", role: .cancel) {}
                Button("清空", role: .destructive) {
                    clearAllData()
                }
            } message: {
                Text("此操作将删除所有科目和学习计划数据，且不可恢复。")
            }
        }
        .preferredColorScheme(settings.isDarkMode ? .dark : .light)
    }
    
    // MARK: - 清空所有数据
    private func clearAllData() {
        // 删除所有科目
        for subject in subjects {
            modelContext.delete(subject)
        }
        
        // 删除所有学习计划
        for plan in studyPlans {
            modelContext.delete(plan)
        }
        
        try? modelContext.save()
    }
}

// MARK: - 时间段设置行
struct TimeSlotRow: View {
    let title: String
    @Binding var startHour: Int
    @Binding var endHour: Int
    
    private var hours: [Int] {
        Array(0...23)
    }
    
    var body: some View {
        HStack {
            Text(title)
            
            Spacer()
            
            Picker("", selection: $startHour) {
                ForEach(hours, id: \.self) { hour in
                    Text(String(format: "%02d:00", hour)).tag(hour)
                }
            }
            .pickerStyle(.menu)
            .frame(width: 80)
            
            Text("-")
                .foregroundColor(.secondary)
            
            Picker("", selection: $endHour) {
                ForEach(hours, id: \.self) { hour in
                    Text(String(format: "%02d:00", hour)).tag(hour)
                }
            }
            .pickerStyle(.menu)
            .frame(width: 80)
        }
    }
}

// MARK: - 考研日期选择器
struct ExamDatePickerView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var settings: UserSettings
    @State private var selectedDate: Date
    
    init(settings: UserSettings) {
        self.settings = settings
        _selectedDate = State(initialValue: settings.examDate)
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                Text("选择考研日期")
                    .font(.title2)
                    .fontWeight(.bold)
                
                DatePicker(
                    "考研日期",
                    selection: $selectedDate,
                    in: Date()...,
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                
                VStack(spacing: 15) {
                    HStack {
                        Text("距离考研还有")
                            .font(.headline)
                        
                        let days = Calendar.current.dateComponents([.day], from: Date().startOfDay, to: selectedDate.startOfDay).day ?? 0
                        
                        Text("\(days)")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                        
                        Text("天")
                            .font(.headline)
                    }
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
                
                Spacer()
            }
            .padding()
            .navigationTitle("设置日期")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("确定") {
                        settings.examDate = selectedDate
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    SettingsView()
        .modelContainer(for: [Subject.self, StudyPlan.self], inMemory: true)
        .environmentObject(UserSettings())
}
