import SwiftUI

struct Note: Codable, Identifiable, Equatable {
    var id = UUID()
    var text: String
    var date: Date

    var title: String {
        let first = text.split(separator: "\n", omittingEmptySubsequences: true).first.map(String.init) ?? ""
        let trimmed = first.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? "New Note" : trimmed
    }
}

final class NotesStore: ObservableObject {
    @Published var notes: [Note] = [] {
        didSet { save() }
    }
    private let key = "notes.v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([Note].self, from: data) {
            notes = decoded
        } else {
            notes = [Note(text: "Welcome to iOS 6!\nTap + to write a new note.", date: Date())]
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(notes) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}

struct NotesApp: View {
    @StateObject private var store = NotesStore()
    @State private var editingID: UUID?

    var body: some View {
        ZStack {
            if let id = editingID {
                NoteEditor(store: store, noteID: id, onBack: closeEditor, onDelete: { delete(id) })
                    .transition(.move(edge: .trailing))
                    .zIndex(1)
            } else {
                notesList
                    .transition(.move(edge: .leading))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: editingID)
    }

    private var sortedNotes: [Note] {
        store.notes.sorted { $0.date > $1.date }
    }

    private var notesList: some View {
        VStack(spacing: 0) {
            NavBar(title: "Notes (\(store.notes.count))", style: .leather,
                   trailing: AnyView(BarButton(title: "+", style: .leather, systemImage: "plus") { newNote() }))
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(sortedNotes) { note in
                        HStack(spacing: 8) {
                            Text(note.title)
                                .font(MarkerFelt.thin(20))
                                .foregroundColor(Color(hex: 0x3B2A1A))
                                .lineLimit(1)
                            Spacer()
                            Text(shortDate(note.date))
                                .font(MarkerFelt.thin(15))
                                .foregroundColor(Color(hex: 0xA0784A))
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(Color(hex: 0xB8955F))
                        }
                        .padding(.leading, 44)
                        .padding(.trailing, 12)
                        .frame(height: 44)
                        .contentShape(Rectangle())
                        .onTapGesture { editingID = note.id }
                    }
                }
            }
            .background(NotePaper(lineSpacing: 44, firstLine: 44))
        }
    }

    private func shortDate(_ date: Date) -> String {
        if Calendar.current.isDateInToday(date) {
            return date.formatted(.dateTime.hour().minute())
        }
        return date.formatted(.dateTime.month(.abbreviated).day())
    }

    private func newNote() {
        let note = Note(text: "", date: Date())
        store.notes.insert(note, at: 0)
        editingID = note.id
    }

    private func closeEditor() {
        editingID = nil
        // Like real iOS, empty notes disappear when you leave them.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            store.notes.removeAll { $0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        }
    }

    private func delete(_ id: UUID) {
        editingID = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            store.notes.removeAll { $0.id == id }
        }
    }
}

struct NotePaper: View {
    var lineSpacing: CGFloat = 30
    var firstLine: CGFloat = 60

    var body: some View {
        Canvas { ctx, size in
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(
                Gradient(colors: [Color(hex: 0xFFF7B4), Color(hex: 0xFCEFA0)]),
                startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
            var y = firstLine
            while y < size.height {
                ctx.fill(Path(CGRect(x: 0, y: y, width: size.width, height: 1)),
                         with: .color(Color(hex: 0xC9BC86).opacity(0.7)))
                y += lineSpacing
            }
            for x in [CGFloat(32), CGFloat(35)] {
                ctx.fill(Path(CGRect(x: x, y: 0, width: 1, height: size.height)),
                         with: .color(Color(hex: 0xD8A48F).opacity(0.75)))
            }
        }
    }
}

struct NoteEditor: View {
    @ObservedObject var store: NotesStore
    let noteID: UUID
    let onBack: () -> Void
    let onDelete: () -> Void
    @FocusState var focused: Bool

    private var note: Note? { store.notes.first { $0.id == noteID } }

    private var textBinding: Binding<String> {
        Binding(
            get: { store.notes.first { $0.id == noteID }?.text ?? "" },
            set: { newValue in
                if let i = store.notes.firstIndex(where: { $0.id == noteID }) {
                    store.notes[i].text = newValue
                    store.notes[i].date = Date()
                }
            })
    }

    var body: some View {
        VStack(spacing: 0) {
            NavBar(title: "Notes", style: .leather,
                   leading: AnyView(BarButton(title: "Notes", kind: .back, style: .leather) {
                       focused = false
                       onBack()
                   }),
                   trailing: focused ? AnyView(BarButton(title: "Done", style: .leather) { focused = false }) : nil)
            ZStack(alignment: .topLeading) {
                NotePaper(lineSpacing: 30, firstLine: 70)
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Text(dayLabel)
                        Spacer()
                        Text((note?.date ?? Date()).formatted(.dateTime.month(.abbreviated).day().hour().minute()))
                    }
                    .font(MarkerFelt.thin(15))
                    .foregroundColor(Color(hex: 0xA0784A))
                    .padding(.leading, 44)
                    .padding(.trailing, 12)
                    .frame(height: 36)
                    TextEditor(text: textBinding)
                        .font(MarkerFelt.thin(21))
                        .foregroundColor(Color(hex: 0x2A1E12))
                        .lineSpacing(5)
                        .scrollContentBackground(.hidden)
                        .background(Color.clear)
                        .padding(.leading, 36)
                        .padding(.trailing, 8)
                        .focused($focused)
                }
            }
            NoteToolbar {
                focused = false
                onDelete()
            }
        }
    }

    private var dayLabel: String {
        guard let date = note?.date else { return "Today" }
        return Calendar.current.isDateInToday(date) ? "Today" : date.formatted(.dateTime.weekday(.wide))
    }
}

struct NoteToolbar: View {
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 44) {
            Image(systemName: "chevron.left").opacity(0.5)
            Image(systemName: "square.and.arrow.up").opacity(0.5)
            Button(action: onDelete) { Image(systemName: "trash") }
                .buttonStyle(.plain)
            Image(systemName: "chevron.right").opacity(0.5)
        }
        .font(.system(size: 18, weight: .semibold))
        .foregroundColor(.white)
        .embossedDark()
        .frame(maxWidth: .infinity)
        .frame(height: 44)
        .background(LinearGradient(colors: BarStyle.leather.colors, startPoint: .top, endPoint: .bottom))
    }
}
