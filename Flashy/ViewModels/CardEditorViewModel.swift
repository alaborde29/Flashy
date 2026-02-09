import Foundation
import SwiftUI
import PhotosUI

@MainActor
@Observable
final class CardEditorViewModel {
    private let cardRepository: CardRepositoryProtocol
    private let existingCard: Card?
    private let deck: Deck

    var title: String
    var frontContent: String
    var backContent: String
    var imageData: Data?
    var selectedPhotoItem: PhotosPickerItem?
    var isSaving = false
    var errorMessage: String?

    // Quiz card fields
    var isQuizCard: Bool
    var quizOptions: [String]
    var correctAnswerIndex: Int

    var isEditing: Bool { existingCard != nil }

    var isValid: Bool {
        let basicValid = !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            !frontContent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty

        if isQuizCard {
            // For quiz cards, need at least 2 options and all non-empty
            let validOptions = quizOptions.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            return basicValid && validOptions.count >= 2 && correctAnswerIndex < validOptions.count
        } else {
            // For regular cards, back content is required
            return basicValid && !backContent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    var frontCharacterCount: Int { frontContent.count }
    var backCharacterCount: Int { backContent.count }

    var isFrontOverLimit: Bool { frontCharacterCount > Card.contentMaxLength }
    var isBackOverLimit: Bool { backCharacterCount > Card.contentMaxLength }

    var validQuizOptionsCount: Int {
        quizOptions.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.count
    }

    init(cardRepository: CardRepositoryProtocol, card: Card? = nil, deck: Deck) {
        self.cardRepository = cardRepository
        self.existingCard = card
        self.deck = deck
        self.title = card?.title ?? ""
        self.frontContent = card?.frontContent ?? ""
        self.backContent = card?.backContent ?? ""
        self.imageData = card?.imageData
        self.isQuizCard = card?.isQuizCard ?? false
        self.quizOptions = card?.quizOptions ?? ["", "", "", ""]
        self.correctAnswerIndex = card?.correctAnswerIndex ?? 0

        // Ensure we always have 4 option slots
        while quizOptions.count < 4 {
            quizOptions.append("")
        }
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

    func addQuizOption() {
        guard quizOptions.count < Card.maxQuizOptions else { return }
        quizOptions.append("")
    }

    func removeQuizOption(at index: Int) {
        guard quizOptions.count > 2, index < quizOptions.count else { return }
        quizOptions.remove(at: index)
        if correctAnswerIndex >= quizOptions.count {
            correctAnswerIndex = 0
        }
    }

    func save() async -> Bool {
        guard isValid, !isFrontOverLimit, !isBackOverLimit else { return false }

        isSaving = true
        errorMessage = nil

        // Clean up quiz options - only keep non-empty ones
        let cleanedOptions = isQuizCard
            ? quizOptions.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
            : []

        do {
            if let card = existingCard {
                card.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
                card.frontContent = frontContent.trimmingCharacters(in: .whitespacesAndNewlines)
                card.backContent = backContent.trimmingCharacters(in: .whitespacesAndNewlines)
                card.imageData = imageData
                card.isQuizCard = isQuizCard
                card.quizOptions = cleanedOptions
                card.correctAnswerIndex = correctAnswerIndex
                try await cardRepository.updateCard(card)
            } else {
                let newCard = Card(
                    title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                    frontContent: frontContent.trimmingCharacters(in: .whitespacesAndNewlines),
                    backContent: backContent.trimmingCharacters(in: .whitespacesAndNewlines),
                    imageData: imageData,
                    isQuizCard: isQuizCard,
                    quizOptions: cleanedOptions,
                    correctAnswerIndex: correctAnswerIndex
                )
                try await cardRepository.createCard(newCard, in: deck)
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
