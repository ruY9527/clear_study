//
//  AddPlanView.swift
//  ClearStudy
//
//  添加学习计划视图
//

import SwiftUI
import SwiftData

struct AddPlanView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let subjects: [Subject]
    let selectedDate: Date
    
    @State private var selectedSubject: Subject?
    @State private var startTime = Date()
    @State private var endTime = Date().addingTimeInterval(3600)
    @State private var planType: PlanType = .daily
    @State private var showingValidationError = false
    @State private var validationMessage = ""
    
    private var availableTimeSlots: [TimeSlot] {
        [.morning, .afternoon, .evening]
    }
    
    var body: some View {
        NavigationStack {
            Form {
                // 科目选择
                Section(header: Text("选择科目")) {
                    if subjects.isEmpty {
                        Text("暂无科目，请先添加科目")
                            .foregroundColor(.secondary)
                    } else {
                        Picker("科目", selection: $selectedSubject) {
                            Text("请选择").tag(nil as Subject?)
                            ForEach(subjects) { subject in
                                HStack {
                                    Circle()
                                        .fill(Color.difficulty(subject.difficulty))
                                        .frame(width: 10, height: 10)
                                    Text("\(subject.code) - \(subject.name)")
                                }
                                .tag(subject as Subject?)
                            }
                        }
                    }
                }
                
                // 时间选择
                Section(header: Text("学习时间")) {
                    DatePicker(
                        "开始时间",
                        selection: $startTime,
                        displayedComponents: [.hourAndMinute]
                    )
                    
                    DatePicker(
                        "结束时间",
                        selection: $endTime,
                        displayedComponents: [.hourAndMinute]
                    )
                    
                    HStack {
                        Text("时长")
                        Spacer()
                        Text(calculateDuration())
                            .foregroundColor(.blue)
                    }
                }
                
                // 计划类型
                Section(header: Text("计划类型")) {
                    Picker("类型", selection: $planType) {
                        ForEach(PlanType.allCases) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                }
                
                // 快速选择时间段
                Section(header: Text("快速选择时间段")) {
                    ForEach(availableTimeSlots) { slot in
                        Button(action: { selectTimeSlot(slot) }) {
                            HStack {
                                Image(systemName: slot.icon)
                                    .foregroundColor(Color.timeSlot(slot))
                                
                                Text(slot.displayName)
                                    .foregroundColor(.primary)
                                
                                Spacer()
                                
                                Text(timeSlotRange(slot))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("添加学习计划")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        savePlan()
                    }
                    .fontWeight(.semibold)
                    .disabled(selectedSubject == nil)
                }
            }
            .alert("验证失败", isPresented: $showingValidationError) {
                Button("确定", role: .cancel) {}
            } message: {
                Text(validationMessage)
            }
            .onAppear {
                // 设置默认时间为当前时间的下一个整点
                let calendar = Calendar.current
                let now = Date()
                let components = calendar.dateComponents([.year, .month, .day, .hour], from: now)
                if let hour = components.hour {
                    let startHour = hour + 1
                    startTime = calendar.date(bySettingHour: startHour, minute: 0, second: 0, of: now) ?? now
                    endTime = startTime.addingTimeInterval(3600)
                }
            }
        }
    }
    
    // MARK: - 计算时长
    private func calculateDuration() -> String {
        let duration = endTime.timeIntervalSince(startTime)
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        
        if duration <= 0 {
            return "无效时间"
        }
        
        if hours > 0 {
            return "\(hours)小时\(minutes)分钟"
        }
        return "\(minutes)分钟"
    }
    
    // MARK: - 时间段范围
    private func timeSlotRange(_ slot: TimeSlot) -> String {
        switch slot {
        case .morning:
            return "08:00 - 12:00"
        case .afternoon:
            return "14:00 - 18:00"
        case .evening:
            return "19:00 - 22:00"
        }
    }
    
    // MARK: - 选择时间段
    private func selectTimeSlot(_ slot: TimeSlot) {
        let calendar = Calendar.current
        
        switch slot {
        case .morning:
            startTime = calendar.date(bySettingHour: 8, minute: 0, second: 0, of: selectedDate) ?? selectedDate
            endTime = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: selectedDate) ?? selectedDate
        case .afternoon:
            startTime = calendar.date(bySettingHour: 14, minute: 0, second: 0, of: selectedDate) ?? selectedDate
            endTime = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: selectedDate) ?? selectedDate
        case .evening:
            startTime = calendar.date(bySettingHour: 19, minute: 0, second: 0, of: selectedDate) ?? selectedDate
            endTime = calendar.date(bySettingHour: 22, minute: 0, second: 0, of: selectedDate) ?? selectedDate
        }
    }
    
    // MARK: - 保存计划
    private func savePlan() {
        guard let subject = selectedSubject else {
            validationMessage = "请选择科目"
            showingValidationError = true
            return
        }
        
        let duration = endTime.timeIntervalSince(startTime)
        if duration <= 0 {
            validationMessage = "结束时间必须晚于开始时间"
            showingValidationError = true
            return
        }
        
        let plan = StudyPlan(
            subjectId: subject.id,
            studyDate: selectedDate,
            startTime: startTime,
            endTime: endTime,
            planType: planType
        )
        
        modelContext.insert(plan)
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    AddPlanView(subjects: [], selectedDate: Date())
        .modelContainer(for: StudyPlan.self, inMemory: true)
}
