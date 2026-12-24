import Foundation

struct NowInfo {
    let currentLesson: Lesson?
    let currentBell: Bell?
    let nextLesson: Lesson?
    let nextBell: Bell?
    let remaining: TimeInterval?
    let isLessonNow: Bool
}

enum TimeService {
    static func weekday(_ date: Date = .now) -> Int {
        let w = Calendar.current.component(.weekday, from: date)
        return w == 1 ? 0 : w - 1
    }
    static func info(lessons: [Lesson], bells: [Bell], now: Date = .now) -> NowInfo {
        let today = lessons.compactMap { l -> (Lesson, Bell)? in
            guard let b = bells.first(where: { $0.n == l.n }) else { return nil }
            return (l, b)
        }
        if let cur = today.first(where: { now >= $0.1.startDate && now < $0.1.endDate }) {
            let next = today.first(where: { $0.1.startDate > now })
            return NowInfo(currentLesson: cur.0, currentBell: cur.1,
                           nextLesson: next?.0, nextBell: next?.1,
                           remaining: cur.1.endDate.timeIntervalSince(now),
                           isLessonNow: true)
        }
        if let nxt = today.first(where: { $0.1.startDate > now }) {
            return NowInfo(currentLesson: nil, currentBell: nil,
                           nextLesson: nxt.0, nextBell: nxt.1,
                           remaining: nxt.1.startDate.timeIntervalSince(now),
                           isLessonNow: false)
        }
        return NowInfo(currentLesson: nil, currentBell: nil,
                       nextLesson: nil, nextBell: nil, remaining: nil, isLessonNow: false)
    }
    static func format(_ t: TimeInterval) -> String {
        let s = max(0, Int(t))
        let m = s / 60, sec = s % 60
        if m >= 60 { return "\(m/60) ч \(m%60) мин" }
        return m > 0 ? "\(m) мин \(sec) с" : "\(sec) с"
    }
}
