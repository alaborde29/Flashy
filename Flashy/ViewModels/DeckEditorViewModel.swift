import Foundation
import SwiftUI
import PhotosUI

@MainActor
@Observable
final class DeckEditorViewModel {
    private let deckRepository: DeckRepositoryProtocol
    private let existingDeck: Deck?

    var title: String
    var descriptionText: String
    var selectedColorHex: String
    var iconName: String?
    var imageData: Data?
    var selectedPhotoItem: PhotosPickerItem?
    var tags: [String]
    var newTag: String = ""
    var isSaving = false
    var errorMessage: String?

    var isEditing: Bool { existingDeck != nil }

    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    init(deckRepository: DeckRepositoryProtocol, deck: Deck? = nil) {
        self.deckRepository = deckRepository
        self.existingDeck = deck
        self.title = deck?.title ?? ""
        self.descriptionText = deck?.descriptionText ?? ""
        self.selectedColorHex = deck?.colorHex ?? Color.deckColorHexes[0]
        self.iconName = deck?.iconName
        self.imageData = deck?.imageData
        self.tags = deck?.tags ?? []
    }

    func loadSelectedPhoto() async {
        guard let item = selectedPhotoItem else { return }

        do {
            if let data = try await item.loadTransferable(type: Data.self) {
                imageData = data
            }
        } catch {
            errorMessage = "Failed to load image"
        }
    }

    func removeImage() {
        imageData = nil
        selectedPhotoItem = nil
    }

    func addTag() {
        let tag = newTag.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !tag.isEmpty, !tags.contains(tag), tags.count < 5 else { return }
        tags.append(tag)
        newTag = ""
    }

    func removeTag(_ tag: String) {
        tags.removeAll { $0 == tag }
    }

    func save() async -> Bool {
        guard isValid else { return false }

        isSaving = true
        errorMessage = nil

        do {
            if let deck = existingDeck {
                deck.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
                deck.descriptionText = descriptionText.isEmpty ? nil : descriptionText
                deck.colorHex = selectedColorHex
                deck.iconName = iconName
                deck.imageData = imageData
                deck.tags = tags
                try await deckRepository.updateDeck(deck)
            } else {
                let newDeck = Deck(
                    title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                    descriptionText: descriptionText.isEmpty ? nil : descriptionText,
                    colorHex: selectedColorHex,
                    iconName: iconName,
                    imageData: imageData,
                    tags: tags
                )
                try await deckRepository.createDeck(newDeck)
            }
            isSaving = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            isSaving = false
            return false
        }
    }
}
