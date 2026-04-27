//
//  ColorExtensions.swift
//  ClearStudy
//
//  颜色扩展
//

import SwiftUI

extension Color {
    // 主色调
    static let appPrimary = Color("AppPrimary")
    static let appSecondary = Color("AppSecondary")
    static let appAccent = Color("AppAccent")
    
    // 科目难度颜色
    static func difficulty(_ difficulty: Difficulty) -> Color {
        switch difficulty {
        case .easy: return .green
        case .medium: return .orange
        case .hard: return .red
        }
    }
    
    // 时间段颜色
    static func timeSlot(_ slot: TimeSlot) -> Color {
        switch slot {
        case .morning: return .orange
        case .afternoon: return .blue
        case .evening: return .purple
        }
    }
}

// MARK: - 渐变色
extension LinearGradient {
    static let primaryGradient = LinearGradient(
        colors: [Color.blue, Color.purple],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let cardGradient = LinearGradient(
        colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - 视图扩展
extension View {
    // 卡片样式
    func cardStyle() -> some View {
        self
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    // 主按钮样式
    func primaryButtonStyle() -> some View {
        self
            .font(.headline)
            .foregroundColor(.white)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.blue)
            .cornerRadius(12)
    }
}
