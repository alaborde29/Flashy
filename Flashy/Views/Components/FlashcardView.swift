import SwiftUI

struct FlashcardView: View {
    let card: Card
    let colorHex: String
    let onSwipeLeft: () -> Void

    @State private var isFlipped = false
    @State private var offset: CGSize = .zero
    @State private var rotation: Double = 0
    @State private var scale: CGFloat = 1

    // Quiz state
    @State private var selectedAnswerIndex: Int? = nil
    @State private var hasAnswered = false

    private let swipeThreshold: CGFloat = 100

    var gradient: LinearGradient {
        deckGradient(for: colorHex)
    }

    var body: some View {
        GeometryReader { geometry in
            let cardWidth = geometry.size.width - 48
            let cardHeight = geometry.size.height * 0.65

            if card.isQuizCard {
                // Quiz card - no flip, just show question and options
                quizCardView(width: cardWidth, height: cardHeight)
                    .frame(width: cardWidth, height: cardHeight)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                    .offset(x: offset.width, y: offset.height)
                    .rotationEffect(.degrees(rotation))
                    .scaleEffect(scale)
                    .gesture(swipeGesture)
            } else {
                // Regular flashcard with flip
                ZStack {
                    cardBack(width: cardWidth, height: cardHeight)
                        .opacity(isFlipped ? 1 : 0)
                        .rotation3DEffect(
                            .degrees(isFlipped ? 0 : 180),
                            axis: (x: 0, y: 1, z: 0),
                            perspective: 0.5
                        )

                    cardFront(width: cardWidth, height: cardHeight)
                        .opacity(isFlipped ? 0 : 1)
                        .rotation3DEffect(
                            .degrees(isFlipped ? -180 : 0),
                            axis: (x: 0, y: 1, z: 0),
                            perspective: 0.5
                        )
                }
                .frame(width: cardWidth, height: cardHeight)
                .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                .offset(x: offset.width, y: offset.height)
                .rotationEffect(.degrees(rotation))
                .scaleEffect(scale)
                .gesture(swipeGesture)
                .onTapGesture {
                    flipCard()
                }
            }
        }
    }

    private var swipeGesture: some Gesture {
        DragGesture()
            .onChanged { gesture in
                offset = gesture.translation
                rotation = Double(gesture.translation.width / 25)
                scale = 1 - abs(gesture.translation.width) / 1000
            }
            .onEnded { gesture in
                if gesture.translation.width < -swipeThreshold {
                    swipeOffScreen()
                } else {
                    resetPosition()
                }
            }
    }

    // MARK: - Regular Card Views

    private func cardFront(width: CGFloat, height: CGFloat) -> some View {
        ModernCardSide(
            title: card.title,
            content: card.frontContent,
            sideLabel: "QUESTION",
            gradient: gradient,
            colorHex: colorHex,
            imageData: card.imageData,
            width: width,
            height: height
        )
    }

    private func cardBack(width: CGFloat, height: CGFloat) -> some View {
        ModernCardSide(
            title: card.title,
            content: card.backContent,
            sideLabel: "ANSWER",
            gradient: gradient,
            colorHex: colorHex,
            imageData: nil,
            width: width,
            height: height
        )
    }

    // MARK: - Quiz Card View

    private func quizCardView(width: CGFloat, height: CGFloat) -> some View {
        VStack(spacing: 0) {
            // Header with gradient
            ZStack {
                gradient

                VStack(spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: "questionmark.circle.fill")
                            .font(.caption)
                        Text("QUIZ")
                            .font(.caption.weight(.bold))
                            .tracking(2)
                    }
                    .foregroundStyle(.white.opacity(0.7))

                    Text(card.title)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding(.vertical, 20)
            }
            .frame(height: height * 0.2)

            // Question and options
            ScrollView {
                VStack(spacing: 16) {
                    // Question
                    if let imageData = card.imageData, let uiImage = UIImage(data: imageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 100)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    Text(card.frontContent)
                        .font(.headline)
                        .foregroundStyle(AppTheme.textPrimary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)

                    // Answer options
                    VStack(spacing: 10) {
                        ForEach(Array(card.quizOptions.enumerated()), id: \.offset) { index, option in
                            QuizOptionButton(
                                option: option,
                                index: index,
                                isSelected: selectedAnswerIndex == index,
                                isCorrect: index == card.correctAnswerIndex,
                                hasAnswered: hasAnswered,
                                colorHex: colorHex
                            ) {
                                selectAnswer(index)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
                .padding(.vertical, 20)
            }

            // Footer hint
            HStack(spacing: 8) {
                if hasAnswered {
                    Image(systemName: "arrow.left")
                    Text("Swipe for next")
                } else {
                    Image(systemName: "hand.tap")
                    Text("Select an answer")
                }
            }
            .font(.caption)
            .foregroundStyle(AppTheme.textTertiary)
            .padding(.bottom, 16)
        }
        .frame(width: width, height: height)
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.2), Color.white.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color(hex: colorHex).opacity(0.3), radius: 30, x: 0, y: 15)
    }

    // MARK: - Actions

    private func selectAnswer(_ index: Int) {
        guard !hasAnswered else { return }

        selectedAnswerIndex = index
        hasAnswered = true

        if index == card.correctAnswerIndex {
            HapticManager.success()
        } else {
            HapticManager.error()
        }
    }

    private func flipCard() {
        HapticManager.cardFlip()
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
            isFlipped.toggle()
        }
    }

    private func swipeOffScreen() {
        HapticManager.cardSwipe()
        withAnimation(.easeOut(duration: 0.3)) {
            offset = CGSize(width: -500, height: 0)
            rotation = -30
            scale = 0.8
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            onSwipeLeft()
            offset = .zero
            rotation = 0
            scale = 1
            isFlipped = false
            selectedAnswerIndex = nil
            hasAnswered = false
        }
    }

    private func resetPosition() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            offset = .zero
            rotation = 0
            scale = 1
        }
    }
}

// MARK: - Quiz Option Button

struct QuizOptionButton: View {
    let option: String
    let index: Int
    let isSelected: Bool
    let isCorrect: Bool
    let hasAnswered: Bool
    let colorHex: String
    let action: () -> Void

    private var backgroundColor: Color {
        if !hasAnswered {
            return isSelected ? Color(hex: colorHex).opacity(0.2) : AppTheme.surfaceLight
        }

        if isCorrect {
            return AppTheme.success.opacity(0.2)
        } else if isSelected {
            return AppTheme.error.opacity(0.2)
        }
        return AppTheme.surfaceLight
    }

    private var borderColor: Color {
        if !hasAnswered {
            return isSelected ? Color(hex: colorHex) : Color.white.opacity(0.1)
        }

        if isCorrect {
            return AppTheme.success
        } else if isSelected {
            return AppTheme.error
        }
        return Color.white.opacity(0.1)
    }

    private var iconName: String? {
        guard hasAnswered else { return nil }

        if isCorrect {
            return "checkmark.circle.fill"
        } else if isSelected {
            return "xmark.circle.fill"
        }
        return nil
    }

    private var iconColor: Color {
        if isCorrect {
            return AppTheme.success
        } else {
            return AppTheme.error
        }
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                // Option letter
                Text(String(Character(UnicodeScalar(65 + index)!)))
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(hasAnswered && isCorrect ? AppTheme.success : AppTheme.textSecondary)
                    .frame(width: 28, height: 28)
                    .background(
                        Circle()
                            .fill(hasAnswered && isCorrect ? AppTheme.success.opacity(0.2) : AppTheme.surface)
                    )

                // Option text
                Text(option)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textPrimary)
                    .multilineTextAlignment(.leading)

                Spacer()

                // Result icon
                if let iconName {
                    Image(systemName: iconName)
                        .font(.title3)
                        .foregroundStyle(iconColor)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(borderColor, lineWidth: hasAnswered && (isCorrect || isSelected) ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(hasAnswered)
    }
}

// MARK: - Modern Card Side

struct ModernCardSide: View {
    let title: String
    let content: String
    let sideLabel: String
    let gradient: LinearGradient
    let colorHex: String
    let imageData: Data?
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            // Header with gradient
            ZStack {
                gradient

                VStack(spacing: 8) {
                    Text(sideLabel)
                        .font(.caption.weight(.bold))
                        .tracking(2)
                        .foregroundStyle(.white.opacity(0.7))

                    Text(title)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding(.vertical, 24)
            }
            .frame(height: height * 0.25)

            // Content area
            ScrollView {
                VStack(spacing: 20) {
                    if let imageData, let uiImage = UIImage(data: imageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 150)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    Text(content)
                        .font(.title3)
                        .foregroundStyle(AppTheme.textPrimary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
                .padding(.vertical, 32)
            }

            // Footer hint
            HStack(spacing: 8) {
                Image(systemName: "hand.tap")
                Text("Tap to flip")

                Text("•")

                Image(systemName: "arrow.left")
                Text("Swipe for next")
            }
            .font(.caption)
            .foregroundStyle(AppTheme.textTertiary)
            .padding(.bottom, 20)
        }
        .frame(width: width, height: height)
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.2), Color.white.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color(hex: colorHex).opacity(0.3), radius: 30, x: 0, y: 15)
    }
}

// MARK: - Flashcard Stack

struct FlashcardStackView: View {
    let cards: [Card]
    let currentIndex: Int
    let colorHex: String
    let onSwipeLeft: () -> Void

    private var visibleCards: ArraySlice<Card> {
        let start = currentIndex
        let end = min(currentIndex + 3, cards.count)
        guard start < cards.count else { return [] }
        return cards[start..<end]
    }

    var body: some View {
        ZStack {
            ForEach(Array(visibleCards.enumerated().reversed()), id: \.element.id) { offset, card in
                let isTopCard = offset == 0

                if isTopCard {
                    FlashcardView(
                        card: card,
                        colorHex: colorHex,
                        onSwipeLeft: onSwipeLeft
                    )
                } else {
                    stackedCardPlaceholder(offset: offset)
                }
            }
        }
    }

    private func stackedCardPlaceholder(offset: Int) -> some View {
        GeometryReader { geo in
            RoundedRectangle(cornerRadius: 28)
                .fill(AppTheme.surfaceLight)
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .stroke(Color.white.opacity(0.05), lineWidth: 1)
                )
                .frame(
                    width: geo.size.width - 48 - CGFloat(offset) * 20,
                    height: geo.size.height * 0.65
                )
                .position(x: geo.size.width / 2, y: geo.size.height / 2 + CGFloat(offset) * 12)
                .opacity(1 - Double(offset) * 0.3)
        }
    }
}

#Preview {
    ZStack {
        AppTheme.background
            .ignoresSafeArea()

        FlashcardView(
            card: Card(
                title: "Spanish Vocabulary",
                frontContent: "What is the Spanish word for 'Hello'?",
                backContent: "Hola",
                isQuizCard: true,
                quizOptions: ["Hola", "Adios", "Gracias", "Por favor"],
                correctAnswerIndex: 0
            ),
            colorHex: "#667EEA",
            onSwipeLeft: {}
        )
    }
}
