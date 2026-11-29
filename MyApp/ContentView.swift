import SwiftUI

struct TaskItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var done = false
}

final class Store: ObservableObject {
    @Published var items: [TaskItem] = [] { didSet { save() } }
    private let key = "tasks"
    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([TaskItem].self, from: data) {
            items = saved
        }
    }
    private func save() {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}

struct ContentView: View {
    @StateObject private var store = Store()
    @State private var newTitle = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        TextField("Новая задача", text: $newTitle)
                            .onSubmit(add)
                        Button(action: add) {
                            Image(systemName: "plus.circle.fill").font(.title2)
                        }
                        .disabled(newTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
                Section("Задачи: \(store.items.filter { !$0.done }.count) осталось") {
                    ForEach($store.items) { $item in
                        Button {
                            withAnimation { item.done.toggle() }
                        } label: {
                            HStack {
                                Image(systemName: item.done ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(item.done ? .green : .gray)
                                Text(item.title)
                                    .strikethrough(item.done)
                                    .foregroundColor(item.done ? .secondary : .primary)
                            }
                        }
                    }
                    .onDelete { store.items.remove(atOffsets: $0) }
                    .onMove { store.items.move(fromOffsets: $0, toOffset: $1) }
                }
            }
            .navigationTitle("Мои дела")
            .toolbar { EditButton() }
        }
    }

    private func add() {
        let t = newTitle.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty else { return }
        withAnimation { store.items.insert(TaskItem(title: t), at: 0) }
        newTitle = ""
    }
}
