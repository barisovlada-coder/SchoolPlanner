import Foundation
import Combine

struct DiaryLesson: Identifiable, Codable, Hashable {
    var id: String { "\(day)-\(n)-\(subject)-\(time)" }
    let day: String
    let n: Int
    let time: String
    let subject: String
    let homework: String
    let topic: String
    let grade: Int?
}

final class DiaryService: ObservableObject {
    @Published var lessons: [DiaryLesson] = []
    @Published var grades: [Grade] = []
    @Published var homework: [Homework] = []

    private let key = "diary_cache_v3"
    init() { load() }

    func update(_ new: [DiaryLesson]) {
        lessons = new
        grades = new.compactMap { l in
            guard let g = l.grade else { return nil }
            return Grade(id: UUID(), subject: l.subject, value: g, date: .now, comment: l.topic)
        }
        homework = new.filter { !$0.homework.isEmpty }.map {
            Homework(id: UUID(), subject: $0.subject, text: $0.homework, due: .now, done: false)
        }
        save()
    }

    var byDay: [(day: String, lessons: [DiaryLesson])] {
        let order = ["Понедельник", "Вторник", "Среда", "Четверг", "Пятница", "Суббота", "Воскресенье"]
        let grouped = Dictionary(grouping: lessons) { $0.day }
        return grouped.keys
            .sorted { (order.firstIndex(of: $0) ?? 99) < (order.firstIndex(of: $1) ?? 99) }
            .map { ($0, grouped[$0]!.sorted { $0.n < $1.n }) }
    }

    private func save() {
        if let d = try? JSONEncoder().encode(lessons) {
            UserDefaults.standard.set(d, forKey: key)
        }
    }
    private func load() {
        if let d = UserDefaults.standard.data(forKey: key),
           let arr = try? JSONDecoder().decode([DiaryLesson].self, from: d) {
            lessons = arr
            grades = arr.compactMap { l in
                guard let g = l.grade else { return nil }
                return Grade(id: UUID(), subject: l.subject, value: g, date: .now, comment: l.topic)
            }
            homework = arr.filter { !$0.homework.isEmpty }.map {
                Homework(id: UUID(), subject: $0.subject, text: $0.homework, due: .now, done: false)
            }
        }
    }
}
