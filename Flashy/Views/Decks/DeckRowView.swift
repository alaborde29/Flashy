import SwiftUI

struct DeckRowView: View {
    let deck: Deck

    var body: some View {
        HStack(spacing: 16) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(hex: deck.colorHex))
                .frame(width: 60, height: 60)
                .overlay {
                    if let iconName = deck.iconName {
                        Image(systemName: iconName)
                            .font(.title2)
                            .foregroundStyle(.white)
                    } else {
                        Image(systemName: "rectangle.stack.fill")
                            .font(.title2)
                            .foregroundStyle(.white)
                    }
                }

            VStack(alignment: .leading, spacing: 4) {
                Text(deck.title)
                    .font(.headline)
                    .lineLimit(1)

                Text("\(deck.cards.count) card\(deck.cards.count == 1 ? "" : "s")")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }
}

#Preview {
    let deck = Deck(title: "Spanish Vocabulary", colorHex: "#FF9500")
    return DeckRowView(deck: deck)
        .padding()
}
