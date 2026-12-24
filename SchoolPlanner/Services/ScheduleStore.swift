import Foundation
import Combine

final class ScheduleStore: ObservableObject {
    @Published var file: ScheduleFile?
    init() { load() }
    func load() {
        guard let url = Bundle.main.url(forResource: "schedule", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            print("schedule.json not found in bundle")
            return
        }
        do { file = try JSONDecoder().decode(ScheduleFile.self, from: data) }
        catch { print("decode error: \(error)") }
    }
    var bells: [Bell] { file?.bells ?? [] }
    func lessons(for weekday: Int) -> [Lesson] { file?.allDays[weekday] ?? [] }
    func bell(for n: Int) -> Bell? { bells.first { $0.n == n } }
}
