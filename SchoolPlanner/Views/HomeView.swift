import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: ScheduleStore
    @EnvironmentObject var theme: ThemeManager
    @StateObject var diary = DiaryService()

    var body: some View {
        let wd = TimeService.weekday()
        let lessons = store.lessons(for: wd)
        TimelineView(.periodic(from: .now, by: 1)) { ctx in
            let info = TimeService.info(lessons: lessons, bells: store.bells, now: ctx.date)
            let p = theme.palette
            ScrollView {
                VStack(spacing: 18) {
                    header(info: info, p: p)
                    statusCard(info: info, p: p)
                    if !diary.homework.isEmpty {
                        diaryBlock(p: p)
                    }
                    todayList(lessons: lessons, p: p)
                }
                .padding()
            }
            .background(p.background.ignoresSafeArea())
        }
    }

    func header(info: NowInfo, p: Palette) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(weekdayName()).font(.largeTitle.bold()).foregroundStyle(p.textPrimary)
            Text(info.isLessonNow ? "Идёт урок" : "Перемена")
                .foregroundStyle(p.textSecondary)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }

    func statusCard(info: NowInfo, p: Palette) -> some View {
        let lesson = info.isLessonNow ? info.currentLesson : info.nextLesson
        let bell = info.isLessonNow ? info.currentBell : info.nextBell
        let total: TimeInterval = info.isLessonNow ? 2400 : 900
        let progress = info.remaining.map { max(0, min(1, 1 - $0 / total)) } ?? 0

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(info.isLessonNow ? "Сейчас идёт" : "Следующий урок")
                    .font(.caption).foregroundStyle(p.textSecondary)
                Spacer()
                if let rem = info.remaining {
                    Text(TimeService.format(rem))
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(p.primary)
                }
            }
            if let l = lesson, let b = bell {
                Text(l.subject)
                    .font(.title2.bold())
                    .foregroundStyle(p.textPrimary)
                HStack(spacing: 16) {
                    Label(l.room.isEmpty ? "—" : "каб. \(l.room)", systemImage: "door.left.hand.open")
                    Label("\(b.start)–\(b.end)", systemImage: "clock")
                }
                .font(.subheadline)
                .foregroundStyle(p.textSecondary)
            } else {
                Text("Уроков больше нет")
                    .font(.title3.bold())
                    .foregroundStyle(p.textPrimary)
            }
            if lesson != nil {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(p.primary.opacity(0.15))
                        Capsule().fill(
                            LinearGradient(colors: [p.primary, p.secondary],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .frame(width: geo.size.width * progress)
                    }
                }
                .frame(height: 8)
                .animation(.easeInOut(duration: 0.3), value: progress)
            }
        }
        .padding()
        .background(p.card, in: RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.15), radius: 12, y: 4)
    }

    func diaryBlock(p: Palette) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "book.fill").foregroundStyle(p.primary)
                Text("Домашнее задание").font(.headline).foregroundStyle(p.textPrimary)
            }
            ForEach(diary.homework.prefix(3)) { h in
                VStack(alignment: .leading, spacing: 3) {
                    Text(h.subject).font(.subheadline).bold().foregroundStyle(p.textPrimary)
                    Text(h.text).font(.caption).foregroundStyle(p.textSecondary)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(p.background.opacity(0.5), in: RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding()
        .background(p.card, in: RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
    }

    func todayList(lessons: [Lesson], p: Palette) -> some View {
        VStack(spacing: 12) {
            ForEach(lessons) { l in
                HStack {
                    Text("\(l.n)").font(.headline).foregroundStyle(p.primary).frame(width: 30)
                    VStack(alignment: .leading) {
                        Text(l.subject).foregroundStyle(p.textPrimary)
                        Text(l.room.isEmpty ? "—" : "каб. \(l.room)")
                            .font(.caption).foregroundStyle(p.textSecondary)
                    }
                    Spacer()
                }
                .padding()
                .background(p.card, in: RoundedRectangle(cornerRadius: 16))
            }
        }
    }

    func weekdayName() -> String {
        let names = ["Воскресенье","Понедельник","Вторник","Среда","Четверг","Пятница","Суббота"]
        return names[Calendar.current.component(.weekday, from: .now) - 1]
    }
}
