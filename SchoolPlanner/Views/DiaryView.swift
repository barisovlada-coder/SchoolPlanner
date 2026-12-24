import SwiftUI

struct DiaryView: View {
    @StateObject var service = DiaryService()
    let url = URL(string: "https://cop.admhmao.ru/journal-app")!

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Дневник").font(.title2.bold())
                Spacer()
            }.padding()

            DiaryWebView(url: url) { lessons in
                service.update(lessons)
            }
            .frame(height: 220)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(service.byDay, id: \.day) { group in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(group.day).font(.headline)
                            ForEach(group.lessons) { l in
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text("\(l.n). \(l.subject)").bold()
                                        Spacer()
                                        if let g = l.grade {
                                            Text("\(g)")
                                                .padding(.horizontal, 8).padding(.vertical, 2)
                                                .background(g >= 4 ? Color.green.opacity(0.2) : Color.red.opacity(0.2))
                                                .cornerRadius(8)
                                        }
                                    }
                                    Text(l.time).font(.caption).foregroundStyle(.secondary)
                                    if !l.topic.isEmpty {
                                        Text("Тема: \(l.topic)").font(.caption).foregroundStyle(.secondary)
                                    }
                                    if !l.homework.isEmpty {
                                        Text("ДЗ: \(l.homework)").font(.caption).foregroundStyle(.primary)
                                    }
                                }
                                .padding(10)
                                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                }.padding()
            }
        }
    }
}
