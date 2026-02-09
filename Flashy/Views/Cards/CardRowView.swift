import SwiftUI

struct CardRowView: View {
    @Environment(\.dependencyContainer) private var container

    @State private var showingEditSheet = false
    @State private var isDuplicating = false

    let card: Card
    let deck: Deck
    var onUpdate: (() -> Void)?

    var body: some View {
        Button {
            showingEditSheet = true
        } label: {
            HStack(spacing: 12) {
                if let imageData = card.imageData, let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 44, height: 44)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(card.title)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.primary)
                        .lineLimit(1)

                    Text(card.frontContent)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                showingEditSheet = true
            } label: {
                Label("Edit", systemImage: "pencil")
            }

            Button {
                Task {
                    await duplicateCard()
                }
            } label: {
                Label("Duplicate", systemImage: "doc.on.doc")
            }
            .disabled(isDuplicating)
        }
        .swipeActions(edge: .leading) {
            Button {
                Task {
                    await duplicateCard()
                }
            } label: {
                Label("Duplicate", systemImage: "doc.on.doc")
            }
            .tint(Color(hex: deck.colorHex))
        }
        .sheet(isPresented: $showingEditSheet) {
            if let container {
                NavigationStack {
                    CardEditorView(card: card, deck: deck)
                        .environment(\.dependencyContainer, container)
                }
            }
        }
        .onChange(of: showingEditSheet) { _, newValue in
            if !newValue {
                onUpdate?()
            }
        }
    }

    private func duplicateCard() async {
        guard let cardRepository = container?.cardRepository else { return }

        isDuplicating = true

        do {
            let duplicated = card.duplicate()
            try await cardRepository.createCard(duplicated, in: deck)
            HapticManager.notification(.success)
            onUpdate?()
        } catch {
            HapticManager.error()
        }

        isDuplicating = false
    }
}

#Preview {
    let deck = Deck(title: "Test", colorHex: "#007AFF")
    let card = Card(title: "Test Card", frontContent: "Front text", backContent: "Back text")
    return CardRowView(card: card, deck: deck)
        .padding()
}
