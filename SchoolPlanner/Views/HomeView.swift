    func diaryBlock(p: Palette) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Домашнее задание").font(.headline).foregroundStyle(p.textPrimary)
            ForEach(diary.homework.prefix(3)) { h in
                VStack(alignment: .leading, spacing: 2) {
                    Text(h.subject).font(.subheadline).bold().foregroundStyle(p.textPrimary)
                    Text(h.text).font(.caption).foregroundStyle(p.textSecondary)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(p.card, in: RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding()
        .background(p.card.opacity(0.6), in: RoundedRectangle(cornerRadius: 20))
    }
