import SwiftUI

struct DiaryView: View {
    @EnvironmentObject var service: DiaryService
    @EnvironmentObject var theme: ThemeManager
    let url = URL(string: "https://cop.admhmao.ru/journal-app")!

    var body: some View {
        let p = theme.palette
        VStack(spacing: 0) {
            HStack {
                Text("Дневник").font(.largeTitle.bold()).foregroundStyle(p.textPrimary)
                Spacer()
            }
            .padding(.horizontal)
            .padding(.top, 8)

            DiaryWebView(url: url) { lessons in
                service.update(lessons)
            }
            .frame(height: 180)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal)

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if service.lessons.isEmpty {
                        emptyState(p: p)
                    } else {
                        ForEach(service.byDay, id: \.day) { group in
                            daySection(group: group, p: p)
                        }
                    }
                }
                .padding()
            }
        }
        .background(p.background.ignoresSafeArea())
    }

    func emptyState(p: Palette) -> some View {
        VStack(spacing: 8) {
            Image(systemName: "book.closed").font(.largeTitle).foregroundStyle(p.textSecondary)
            Text("Пока нет данных").foregroundStyle(p.textPrimary)
            Text("Зайди в дневник и подожди пару секунд").font(.caption).foregroundStyle(p.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 40)
    }

    func daySection(group: (day: String, lessons: [DiaryLesson]), p: Palette) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(group.day)
                .font(.headline)
                .foregroundStyle(p.textPrimary)

            ForEach(group.lessons) { l in
                lessonCard(l, p: p)
            }
        }
    }

    func lessonCard(_ l: DiaryLesson, p: Palette) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(l.n)")
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(p.primary, in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(l.subject)
                    .font(.headline)
                    .foregroundStyle(p.textPrimary)
                Text(l.time)
                    .font(.caption)
                    .foregroundStyle(p.textSecondary)
                if !l.topic.isEmpty {
                    Text("Тема: \(l.topic)")
                        .font(.caption)
                        .foregroundStyle(p.textSecondary)
                }
                if !l.homework.isEmpty {
                    HStack(alignment: .top, spacing: 6) {
                        Image(systemName: "book")
                            .font(.caption)
                            .foregroundStyle(p.secondary)
                        Text(l.homework)
                            .font(.caption)
                            .foregroundStyle(p.textPrimary)
                    }
                    .padding(.top, 2)
                }
            }

            Spacer()

            if let g = l.grade {
                Text("\(g)")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(width: 32, height: 32)
                    .background(gradeColor(g), in: RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(12)
        .background(p.card, in: RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 6, y: 2)
    }

    func gradeColor(_ g: Int) -> Color {
        switch g {
        case 5: return Color.green
        case 4: return Color.blue
        case 3: return Color.orange
        default: return Color.red
        }
    }
}
