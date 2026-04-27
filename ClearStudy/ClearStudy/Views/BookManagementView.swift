//
//  BookManagementView.swift
//  ClearStudy
//
//  书籍管理视图 - 管理科目下的书籍列表
//

import SwiftUI
import SwiftData

struct BookManagementView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let subject: Subject
    @Binding var books: [Book]
    
    @State private var showingAddBook = false
    @State private var showingPresetBooks = false
    @State private var editingBook: Book?
    @State private var selectedPresetBooks: Set<PresetBookInfo> = []
    
    private var presetBooks: [PresetBookInfo] {
        PresetBooksService.getPresetBooks(for: subject.code)
    }
    
    private var hasPresetBooks: Bool {
        PresetBooksService.hasPresetBooks(for: subject.code)
    }
    
    private var totalEstimatedHours: Double {
        books.reduce(0) { $0 + $1.estimatedHours }
    }
    
    var body: some View {
        NavigationStack {
            List {
                // 总时长概览
                Section {
                    HStack {
                        Text("预估总学习时长")
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text(String(format: "%.0f小时", totalEstimatedHours))
                            .font(.headline)
                            .foregroundColor(.blue)
                    }
                }
                
                // 书籍列表
                Section("书籍列表") {
                    if books.isEmpty {
                        emptyBooksView
                    } else {
                        ForEach(books.sorted { $0.order < $1.order }) { book in
                            BookRowView(
                                book: book,
                                onEdit: { editingBook = book },
                                onDelete: { deleteBook(book) }
                            )
                        }
                        .onMove { indices, newOffset in
                            var sortedBooks = books.sorted { $0.order < $1.order }
                            sortedBooks.move(fromOffsets: indices, toOffset: newOffset)
                            for (index, book) in sortedBooks.enumerated() {
                                book.order = index
                            }
                            try? modelContext.save()
                        }
                    }
                }
                
                // 添加书籍操作
                Section {
                    // 使用预设书籍
                    if hasPresetBooks {
                        Button(action: { showingPresetBooks = true }) {
                            HStack {
                                Image(systemName: "books.vertical")
                                    .foregroundColor(.blue)
                                
                                Text("添加预设书籍")
                                    .foregroundColor(.primary)
                                
                                Spacer()
                                
                                Text("\(presetBooks.count)本可选")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    
                    // 自定义书籍
                    Button(action: { showingAddBook = true }) {
                        HStack {
                            Image(systemName: "plus.circle")
                                .foregroundColor(.green)
                            
                            Text("添加自定义书籍")
                                .foregroundColor(.primary)
                        }
                    }
                }
            }
            .navigationTitle("\(subject.name)书籍")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("完成") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                        .disabled(books.isEmpty)
                }
            }
            .sheet(isPresented: $showingAddBook) {
                AddBookView(subjectId: subject.id, onSave: addCustomBook)
            }
            .sheet(isPresented: $showingPresetBooks) {
                PresetBooksSelectionView(
                    presetBooks: presetBooks,
                    existingBooks: books,
                    onSelect: addPresetBooks
                )
            }
            .sheet(item: $editingBook) { book in
                EditBookView(book: book)
            }
        }
    }
    
    // MARK: - 空书籍视图
    private var emptyBooksView: some View {
        VStack(spacing: 12) {
            Image(systemName: "books.vertical")
                .font(.largeTitle)
                .foregroundColor(.gray)
            
            Text("暂无书籍")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            if hasPresetBooks {
                Text("该科目有预设书籍可用")
                    .font(.caption)
                    .foregroundColor(.blue)
            } else {
                Text("请添加自定义书籍")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }
    
    // MARK: - 添加自定义书籍
    private func addCustomBook(_ book: Book) {
        book.order = books.count
        modelContext.insert(book)
        books.append(book)
        try? modelContext.save()
    }
    
    // MARK: - 添加预设书籍
    private func addPresetBooks(_ selected: Set<PresetBookInfo>) {
        var currentOrder = books.count
        
        for presetBook in selected.sorted { $0.order < $1.order } {
            let book = presetBook.toBook(subjectId: subject.id)
            book.order = currentOrder
            modelContext.insert(book)
            books.append(book)
            currentOrder += 1
        }
        
        try? modelContext.save()
        showingPresetBooks = false
    }
    
    // MARK: - 删除书籍
    private func deleteBook(_ book: Book) {
        modelContext.delete(book)
        books.removeAll { $0.id == book.id }
        
        // 重新排序
        let sortedBooks = books.sorted { $0.order < $1.order }
        for (index, b) in sortedBooks.enumerated() {
            b.order = index
        }
        
        try? modelContext.save()
    }
}

// MARK: - 书籍行视图
struct BookRowView: View {
    let book: Book
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // 优先级指示
            Circle()
                .fill(priorityColor)
                .frame(width: 8, height: 8)
            
            // 书籍信息
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(book.name)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    if book.isCustom {
                        Image(systemName: "pencil")
                            .font(.caption2)
                            .foregroundColor(.orange)
                    }
                }
                
                HStack(spacing: 8) {
                    if !book.author.isEmpty {
                        Text(book.author)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Text(book.formattedEstimatedTime)
                        .font(.caption)
                        .foregroundColor(.blue)
                    
                    if book.progress > 0 {
                        Text(book.progressText)
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
            }
            
            Spacer()
            
            // 状态标签
            Text(book.status.displayName)
                .font(.caption)
                .foregroundColor(book.status.color)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(book.status.color.opacity(0.15))
                .cornerRadius(6)
        }
        .padding(.vertical, 4)
        .swipeActions(edge: .trailing) {
            Button(role: .destructive, action: onDelete) {
                Label("删除", systemImage: "trash")
            }
            
            Button(action: onEdit) {
                Label("编辑", systemImage: "pencil")
            }
            .tint(.blue)
        }
    }
    
    private var priorityColor: Color {
        switch book.priority {
        case .core: return .red
        case .normal: return .blue
        case .reference: return .gray
        }
    }
}

// MARK: - 添加自定义书籍视图
struct AddBookView: View {
    let subjectId: UUID
    let onSave: (Book) -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var author = ""
    @State private var totalPages = ""
    @State private var estimatedHours = "20"
    @State private var priority: BookPriority = .normal
    @State private var selectedPhases: Set<ReviewPhase> = Set(ReviewPhase.allCases)
    
    var body: some View {
        NavigationStack {
            Form {
                Section("书籍信息") {
                    TextField("书籍名称", text: $name)
                    
                    TextField("作者/出版社", text: $author)
                    
                    TextField("总页数（可选）", text: $totalPages)
                        .keyboardType(.numberPad)
                    
                    TextField("预估学习时长（小时）", text: $estimatedHours)
                        .keyboardType(.decimalPad)
                }
                
                Section("学习设置") {
                    Picker("优先级", selection: $priority) {
                        ForEach(BookPriority.allCases) { p in
                            Text(p.displayName).tag(p)
                        }
                    }
                    
                    // 复习轮次
                    VStack(alignment: .leading, spacing: 8) {
                        Text("复习轮次")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        ForEach(ReviewPhase.allCases) { phase in
                            Toggle(phase.displayName, isOn: Binding(
                                get: { selectedPhases.contains(phase) },
                                set: { if $0 { selectedPhases.insert(phase) } else { selectedPhases.remove(phase) } }
                            ))
                        }
                    }
                }
            }
            .navigationTitle("添加书籍")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        saveBook()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func saveBook() {
        let book = Book(
            subjectId: subjectId,
            name: name,
            author: author,
            totalPages: Int(totalPages) ?? 0,
            estimatedHours: Double(estimatedHours) ?? 20,
            priority: priority,
            status: .notStarted,
            reviewPhases: Array(selectedPhases),
            isCustom: true
        )
        
        onSave(book)
        dismiss()
    }
}

// MARK: - 编辑书籍视图
struct EditBookView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @Bindable var book: Book
    
    @State private var name: String = ""
    @State private var author: String = ""
    @State private var totalPages: String = ""
    @State private var estimatedHours: String = ""
    @State private var priority: BookPriority = .normal
    @State private var status: BookStatus = .notStarted
    @State private var selectedPhases: Set<ReviewPhase> = []
    
    var body: some View {
        NavigationStack {
            Form {
                Section("书籍信息") {
                    TextField("书籍名称", text: $name)
                    
                    TextField("作者/出版社", text: $author)
                    
                    TextField("总页数", text: $totalPages)
                        .keyboardType(.numberPad)
                    
                    TextField("预估学习时长（小时）", text: $estimatedHours)
                        .keyboardType(.decimalPad)
                }
                
                Section("学习状态") {
                    Picker("当前状态", selection: $status) {
                        ForEach(BookStatus.allCases) { s in
                            Text(s.displayName).tag(s)
                        }
                    }
                    
                    Picker("优先级", selection: $priority) {
                        ForEach(BookPriority.allCases) { p in
                            Text(p.displayName).tag(p)
                        }
                    }
                    
                    // 复习轮次
                    VStack(alignment: .leading, spacing: 8) {
                        Text("复习轮次")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        ForEach(ReviewPhase.allCases) { phase in
                            Toggle(phase.displayName, isOn: Binding(
                                get: { selectedPhases.contains(phase) },
                                set: { if $0 { selectedPhases.insert(phase) } else { selectedPhases.remove(phase) } }
                            ))
                        }
                    }
                }
                
                Section("学习进度") {
                    HStack {
                        Text("已完成时长（小时）")
                        
                        Spacer()
                        
                        TextField("", value: $book.completedHours, format: .number)
                            .keyboardType(.decimalPad)
                            .frame(width: 80)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("已完成页数")
                        
                        Spacer()
                        
                        TextField("", value: $book.completedPages, format: .number)
                            .keyboardType(.numberPad)
                            .frame(width: 80)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    // 进度显示
                    HStack {
                        Text("学习进度")
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text(book.progressText)
                            .font(.headline)
                            .foregroundColor(book.progress >= 1.0 ? .green : .blue)
                    }
                }
            }
            .navigationTitle("编辑书籍")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        saveChanges()
                    }
                    .disabled(name.isEmpty)
                }
            }
            .onAppear {
                name = book.name
                author = book.author
                totalPages = String(book.totalPages)
                estimatedHours = String(book.estimatedHours)
                priority = book.priority
                status = book.status
                selectedPhases = Set(book.reviewPhases)
            }
        }
    }
    
    private func saveChanges() {
        book.name = name
        book.author = author
        book.totalPages = Int(totalPages) ?? 0
        book.estimatedHours = Double(estimatedHours) ?? book.estimatedHours
        book.priority = priority
        book.status = status
        book.reviewPhases = Array(selectedPhases)
        
        try? modelContext.save()
        dismiss()
    }
}

// MARK: - 预设书籍选择视图
struct PresetBooksSelectionView: View {
    @Environment(\.dismiss) private var dismiss
    
    let presetBooks: [PresetBookInfo]
    let existingBooks: [Book]
    let onSelect: (Set<PresetBookInfo>) -> Void
    
    @State private var selectedBooks: Set<PresetBookInfo> = []
    
    private var existingBookNames: Set<String> {
        Set(existingBooks.map { $0.name })
    }
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("选择要添加的预设书籍，已添加的书籍会显示灰色")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                ForEach(presetBooks) { presetBook in
                    let isAlreadyAdded = existingBookNames.contains(presetBook.name)
                    
                    HStack(spacing: 12) {
                        // 选择指示
                        Image(systemName: selectedBooks.contains(presetBook) ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(selectedBooks.contains(presetBook) ? .blue : .gray)
                        
                        // 书籍信息
                        VStack(alignment: .leading, spacing: 4) {
                            Text(presetBook.name)
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(isAlreadyAdded ? .secondary : .primary)
                            
                            HStack(spacing: 8) {
                                if !presetBook.author.isEmpty {
                                    Text(presetBook.author)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Text(String(format: "%.0f小时", presetBook.estimatedHours))
                                    .font(.caption)
                                    .foregroundColor(.blue)
                                
                                if presetBook.totalPages > 0 {
                                    Text("\(presetBook.totalPages)页")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            
                            // 优先级标签
                            Text(presetBook.priority.displayName)
                                .font(.caption2)
                                .foregroundColor(presetBook.priority == .core ? .red : .secondary)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(presetBook.priority == .core ? Color.red.opacity(0.1) : Color.gray.opacity(0.1))
                                .cornerRadius(4)
                        }
                        
                        Spacer()
                        
                        if isAlreadyAdded {
                            Text("已添加")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if !isAlreadyAdded {
                            if selectedBooks.contains(presetBook) {
                                selectedBooks.remove(presetBook)
                            } else {
                                selectedBooks.insert(presetBook)
                            }
                        }
                    }
                    .disabled(isAlreadyAdded)
                }
            }
            .navigationTitle("预设书籍")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("添加") {
                        onSelect(selectedBooks)
                    }
                    .disabled(selectedBooks.isEmpty)
                }
            }
        }
    }
}

#Preview {
    BookManagementView(
        subject: Subject(code: "408", name: "计算机学科专业基础"),
        books: .constant([])
    )
    .modelContainer(for: [Subject.self, Book.self], inMemory: true)
}