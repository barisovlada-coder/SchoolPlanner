import Foundation

struct Bell: Identifiable, Codable, Hashable {
    let n: Int
    let start: String
    let end: String
    var id: Int { n }
    var startDate: Date { Self.time(start) }
    var endDate: Date { Self.time(end) }
    static func time(_ s: String, on day: Date = .now) -> Date {
        let parts = s.split(separator: ":").compactMap { Int($0) }
        var comps = Calendar.current.dateComponents([.year, .month, .day], from: day)
        comps.hour = parts.first ?? 0
        comps.minute = parts.count > 1 ? parts[1] : 0
        comps.second = 0
        return Calendar.current.date(from: comps) ?? day
    }
}

struct Lesson: Identifiable, Codable, Hashable {
    let n: Int
    let subject: String
    let room: String
    var id: Int { n }
}

struct DaySchedule: Codable {
    let lessons: [Lesson]
    let bells: [Bell]
    func lesson(at n: Int) -> Lesson? { lessons.first { $0.n == n } }
    func bell(at n: Int) -> Bell? { bells.first { $0.n == n } }
}

struct ScheduleFile: Codable {
    let className: String
    let bells: [Bell]
    let days: [String: [Lesson]]
    var allDays: [Int: [Lesson]] {
        Dictionary(uniqueKeysWithValues: days.map { (Int($0.key) ?? 0, $0.value) })
    }
}

struct Grade: Identifiable, Codable, Hashable {
    let id: UUID
    var subject: String
    var value: Int
    var date: Date
    var comment: String?
}

struct Homework: Identifiable, Codable, Hashable {
    let id: UUID
    var subject: String
    var text: String
    var due: Date
    var done: Bool
}
