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
                VStack(spacing: 20) {
                    header(info: info, p: p)
                    ring(info: info, p: p)
                    if let l = info.nextLesson, let b = info.nextBell {
                        nextCard(lesson: l, bell: b, p: p)
                    }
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
            Text(info.isLessonNow ? "Сейчас идёт урок" : "Сейчас переменка")
                .foregroundStyle(p.textSecondary)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }

    func ring(info: NowInfo, p: Palette) -> some View {
        let total: TimeInterval = info.isLessonNow ? 2400 : 900
        let progress = info.remaining.map { 1 - max(0, min(1, $0 / total)) } ?? 0
        return ZStack {
            Circle().stroke(p.primary.opacity(0.15), lineWidth: 14)
            Circle().trim(from: 0, to: progress)
                .stroke(AngularGradient(colors: [p.primary, p.secondary], center: .center),
                        style: StrokeStyle(lineWidth: 14, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.3), value: progress)
            VStack(spacing: 4) {
                Text(info.remaining.map { TimeService.format($0) } ?? "—")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(p.textPrimary)
                Text(info.isLessonNow ? "до конца урока" : "до звонка")
                    .font(.caption).foregroundStyle(p.textSecondary)
            }
        }.frame(width: 220, height: 220)
    }

    func nextCard(lesson: Lesson, bell: Bell, p: Palette) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Следующий урок").font(.caption).foregroundStyle(p.textSecondary)
            Text(lesson.subject).font(.title2.bold()).foregroundStyle(p.textPrimary)
            HStack {
                Label(lesson.room.isEmpty ? "—" : lesson.room, systemImage: "door.left.hand.open")
                Spacer()
                Label("\(bell.start)–\(bell.end)", systemImage: "clock")
            }.foregroundStyle(p.textSecondary)
        }
        .padding()
        .background(p.card, in: RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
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
        .shadow(color: .black.opacity(0.05), radius: 8, y: 3)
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
