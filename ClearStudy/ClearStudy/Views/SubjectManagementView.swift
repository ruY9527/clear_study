//
//  SubjectManagementView.swift
//  ClearStudy
//
//  科目管理页面 - 支持书籍细分管理
//

import SwiftUI
import SwiftData

struct SubjectManagementView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Subject.createdAt, order: .reverse) private var subjects: [Subject]
    @Query(sort: \Book.order) private var allBooks: [Book]
    
    @State private var showingAddSheet = false
    @State private var editingSubject: Subject?
    @State private var managingBooksFor: Subject?
    @State private var showingDeleteAlert = false
    @State private var subjectToDelete: Subject?

    var body: some View {
        NavigationStack {
            Group {
                if subjects.isEmpty {
                    emptyStateView
                } else {
                    subjectListView
                }
            }
            .navigationTitle("科目管理")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                SubjectFormView(subject: nil)
            }
            .sheet(item: $editingSubject) { subject in
                SubjectFormView(subject: subject)
            }
            .sheet(item: $managingBooksFor) { subject in
                BookManagementView(
                    subject: subject,
                    books: Binding(
                        get: { allBooks.filter { $0.subjectId == subject.id } },
                        set: { _ in }
                    )
                )
            }
            .alert("确认删除", isPresented: $showingDeleteAlert) {
                Button("取消", role: .cancel) {}
                Button("删除", role: .destructive) {
                    if let subject = subjectToDelete {
                        deleteSubject(subject)
                    }
                }
            } message: {
                Text("确定要删除科目「\(subjectToDelete?.name ?? "")」吗？相关书籍和计划也会被删除。")
            }
        }
    }

    // MARK: - 空状态视图
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "books.vertical")
                .font(.system(size: 60))
                .foregroundColor(.gray)

            Text("暂无科目")
                .font(.title2)
                .foregroundColor(.secondary)

            Text("点击右上角 + 添加第一个考研科目")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Button(action: { showingAddSheet = true }) {
                Text("添加科目")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(Color.blue)
                    .cornerRadius(10)
            }
            .padding(.top, 10)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - 科目列表视图
    private var subjectListView: some View {
        List {
            ForEach(sortedSubjects) { subject in
                SubjectRowView(
                    subject: subject,
                    books: booksForSubject(subject.id),
                    onEdit: { editingSubject = subject },
                    onManageBooks: { managingBooksFor = subject }
                )
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        deleteButton(for: subject)
                    }
                    .swipeActions(edge: .leading) {
                        pinButton(for: subject)
                        manageBooksButton(for: subject)
                    }
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - 获取科目的书籍
    private func booksForSubject(_ subjectId: UUID) -> [Book] {
        allBooks.filter { $0.subjectId == subjectId }
    }

    // MARK: - 排序后的科目（置顶在前）
    private var sortedSubjects: [Subject] {
        subjects.sorted { $0.isPinned && !$1.isPinned }
    }

    // MARK: - 删除按钮
    private func deleteButton(for subject: Subject) -> some View {
        Button(role: .destructive) {
            subjectToDelete = subject
            showingDeleteAlert = true
        } label: {
            Label("删除", systemImage: "trash")
        }
    }

    // MARK: - 置顶按钮
    private func pinButton(for subject: Subject) -> some View {
        Button {
            subject.isPinned.toggle()
            try? modelContext.save()
        } label: {
            Label(
                subject.isPinned ? "取消置顶" : "置顶",
                systemImage: subject.isPinned ? "pin.slash" : "pin"
            )
        }
        .tint(subject.isPinned ? .gray : .blue)
    }

    // MARK: - 管理书籍按钮
    private func manageBooksButton(for subject: Subject) -> some View {
        Button {
            managingBooksFor = subject
        } label: {
            Label("书籍管理", systemImage: "books.vertical")
        }
        .tint(.purple)
    }

    // MARK: - 删除科目（同时删除相关书籍）
    private func deleteSubject(_ subject: Subject) {
        // 删除相关书籍
        let relatedBooks = booksForSubject(subject.id)
        for book in relatedBooks {
            modelContext.delete(book)
        }
        
        modelContext.delete(subject)
        try? modelContext.save()
    }
}

// MARK: - 科目行视图（含书籍信息）
struct SubjectRowView: View {
    let subject: Subject
    let books: [Book]
    let onEdit: () -> Void
    let onManageBooks: () -> Void

    private var totalBookHours: Double {
        books.reduce(0) { $0 + $1.estimatedHours }
    }

    private var completedBookHours: Double {
        books.reduce(0) { $0 + $1.completedHours }
    }

    private var bookProgress: Double {
        guard totalBookHours > 0 else { return 0 }
        return completedBookHours / totalBookHours
    }

    var body: some View {
        VStack(spacing: 12) {
            // 主体信息行
            HStack(spacing: 15) {
                // 科目代码
                ZStack {
                    Circle()
                        .fill(Color.difficulty(subject.difficulty).opacity(0.2))
                        .frame(width: 50, height: 50)

                    Text(subject.code)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(Color.difficulty(subject.difficulty))
                }

                // 科目信息
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(subject.name)
                            .font(.headline)

                        if subject.isPinned {
                            Image(systemName: "pin.fill")
                                .font(.caption2)
                                .foregroundColor(.orange)
                        }
                        
                        // 预设书籍标识
                        if PresetBooksService.hasPresetBooks(for: subject.code) {
                            Image(systemName: "book.closed.fill")
                                .font(.caption2)
                                .foregroundColor(.blue)
                        }
                    }

                    HStack(spacing: 8) {
                        Label(subject.difficulty.displayName, systemImage: "chart.bar")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        if books.isEmpty {
                            Text("点击添加书籍")
                                .font(.caption)
                                .foregroundColor(.orange)
                        } else {
                            Text("\(books.count)本书 · \(String(format: "%.0f", totalBookHours))小时")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }

                Spacer()

                // 箭头指示
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                onEdit()
            }

            // 书籍进度条（如果有书籍）
            if !books.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    // 进度条
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color(.systemGray5))
                                .frame(height: 6)

                            RoundedRectangle(cornerRadius: 4)
                                .fill(progressColor)
                                .frame(width: geometry.size.width * bookProgress, height: 6)
                        }
                    }
                    .frame(height: 6)

                    // 书籍快速入口
                    Button(action: onManageBooks) {
                        HStack {
                            Image(systemName: "books.vertical.fill")
                                .font(.caption)
                                .foregroundColor(.purple)

                            Text("管理书籍")
                                .font(.caption)
                                .foregroundColor(.purple)

                            Spacer()

                            Text(String(format: "%.0f%%", bookProgress * 100))
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(progressColor)

                            Image(systemName: "chevron.right")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(Color.purple.opacity(0.1))
                        .cornerRadius(8)
                    }
                }
            } else {
                // 添加书籍提示
                Button(action: onManageBooks) {
                    HStack {
                        Image(systemName: "plus.circle")
                            .font(.caption)
                            .foregroundColor(.blue)

                        if PresetBooksService.hasPresetBooks(for: subject.code) {
                            Text("添加预设书籍")
                                .font(.caption)
                                .foregroundColor(.blue)
                        } else {
                            Text("添加自定义书籍")
                                .font(.caption)
                                .foregroundColor(.blue)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)
                }
            }
        }
        .padding(.vertical, 5)
    }

    private var progressColor: Color {
        if bookProgress >= 1.0 {
            return .green
        } else if bookProgress >= 0.5 {
            return .blue
        } else if bookProgress > 0 {
            return .orange
        }
        return .gray.opacity(0.5)
    }
}

#Preview {
    SubjectManagementView()
        .modelContainer(for: [Subject.self, Book.self], inMemory: true)
}