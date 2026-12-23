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
            .frame(height: 300)

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Оценки").font(.headline)
                    ForEach(service.grades) { g in
                        HStack {
                            Text(g.subject)
                            Spacer()
                            Text("\(g.value)")
                                .padding(.horizontal, 8).padding(.vertical, 2)
                                .background(g.value >= 4 ? Color.green.opacity(0.2) : Color.red.opacity(0.2))
                                .cornerRadius(8)
                        }
                    }
                    Text("Домашнее задание").font(.headline).padding(.top)
                    ForEach(service.homework) { h in
                        VStack(alignment: .leading) {
                            Text(h.subject).bold()
                            Text(h.text).font(.caption)
                        }
                    }
                }.padding()
            }
        }
    }
}
