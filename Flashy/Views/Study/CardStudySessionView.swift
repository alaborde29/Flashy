import SwiftUI

struct CardStudySessionView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var viewModel: CardStudyViewModel
    @State private var showControls = true
    @State private var backgroundParticles: [StudyParticle] = []

    init(deck: Deck) {
        _viewModel = State(initialValue: CardStudyViewModel(deck: deck))
    }

    var deckColor: LinearGradient {
        deckGradient(for: viewModel.deck.colorHex)
    }

    var body: some View {
        ZStack {
            // Immersive dark background
            AppTheme.background
                .ignoresSafeArea()

            // Ambient gradient orbs
            ambientBackground

            // Floating particles
            particleLayer

            // Main content
            if viewModel.isSessionComplete {
                StudyCompleteView(
                    cardsStudied: viewModel.cards.count,
                    deckTitle: viewModel.deck.title,
                    colorHex: viewModel.deck.colorHex,
                    onRestart: {
                        viewModel.restart()
                    },
                    onDone: {
                        dismiss()
                    }
                )
                .transition(.opacity.combined(with: .scale(scale: 0.9)))
            } else if viewModel.cards.isEmpty {
                emptyStateView
            } else {
                studyContentView
            }
        }
        .animation(.easeInOut(duration: 0.5), value: viewModel.isSessionComplete)
        .onAppear {
            generateParticles()
        }
    }

    // MARK: - Ambient Background

    private var ambientBackground: some View {
        ZStack {
            // Top-left orb
            Circle()
                .fill(Color(hex: viewModel.deck.colorHex).opacity(0.15))
                .frame(width: 300, height: 300)
                .blur(radius: 80)
                .offset(x: -100, y: -200)

            // Bottom-right orb
            Circle()
                .fill(AppTheme.primary.opacity(0.1))
                .frame(width: 250, height: 250)
                .blur(radius: 60)
                .offset(x: 150, y: 300)
        }
    }

    // MARK: - Particle Layer

    private var particleLayer: some View {
        GeometryReader { geo in
            ForEach(backgroundParticles) { particle in
                Circle()
                    .fill(Color(hex: viewModel.deck.colorHex).opacity(particle.opacity))
                    .frame(width: particle.size, height: particle.size)
                    .position(
                        x: particle.x * geo.size.width,
                        y: particle.y * geo.size.height
                    )
                    .blur(radius: particle.size / 4)
            }
        }
        .ignoresSafeArea()
    }

    private func generateParticles() {
        backgroundParticles = (0..<15).map { _ in
            StudyParticle(
                x: CGFloat.random(in: 0...1),
                y: CGFloat.random(in: 0...1),
                size: CGFloat.random(in: 4...12),
                opacity: Double.random(in: 0.1...0.3)
            )
        }
    }

    // MARK: - Empty State

    private var emptyStateView: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(Color(hex: viewModel.deck.colorHex).opacity(0.1))
                    .frame(width: 140, height: 140)

                Circle()
                    .fill(Color(hex: viewModel.deck.colorHex).opacity(0.2))
                    .frame(width: 100, height: 100)

                Image(systemName: "rectangle.stack.badge.plus")
                    .font(.system(size: 50))
                    .foregroundStyle(Color(hex: viewModel.deck.colorHex))
            }

            VStack(spacing: 8) {
                Text("No Cards to Study")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(AppTheme.textPrimary)

                Text("Add some cards to this deck first")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
            }

            Button {
                dismiss()
            } label: {
                Text("Go Back")
                    .frame(width: 140)
            }
            .buttonStyle(PrimaryButtonStyle(gradient: deckColor))
        }
    }

    // MARK: - Study Content

    private var studyContentView: some View {
        VStack(spacing: 0) {
            // Header
            studyHeader
                .padding(.horizontal, 20)
                .padding(.top, 16)

            // Progress bar
            progressBar
                .padding(.horizontal, 20)
                .padding(.top, 16)

            // Cards
            FlashcardStackView(
                cards: viewModel.cards,
                currentIndex: viewModel.currentIndex,
                colorHex: viewModel.deck.colorHex,
                onSwipeLeft: {
                    viewModel.nextCard()
                }
            )
            .frame(maxHeight: .infinity)

            // Controls
            controlsView
                .padding(.bottom, 40)
        }
    }

    // MARK: - Header

    private var studyHeader: some View {
        HStack {
            // Close button
            Button {
                HapticManager.impact(.light)
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(AppTheme.textSecondary)
                    .frame(width: 44, height: 44)
                    .glassBackground(cornerRadius: 22)
            }

            Spacer()

            // Title and progress
            VStack(spacing: 4) {
                Text(viewModel.deck.title)
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)

                Text(viewModel.progressText)
                    .font(.caption)
                    .foregroundStyle(AppTheme.textTertiary)
            }

            Spacer()

            // Shuffle button
            Button {
                HapticManager.impact(.medium)
                viewModel.shuffle()
            } label: {
                Image(systemName: "shuffle")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color(hex: viewModel.deck.colorHex))
                    .frame(width: 44, height: 44)
                    .glassBackground(cornerRadius: 22)
            }
        }
    }

    // MARK: - Progress Bar

    private var progressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Track
                RoundedRectangle(cornerRadius: 4)
                    .fill(AppTheme.surface)
                    .frame(height: 8)

                // Fill
                RoundedRectangle(cornerRadius: 4)
                    .fill(deckColor)
                    .frame(width: geo.size.width * viewModel.progress, height: 8)
                    .shadow(color: Color(hex: viewModel.deck.colorHex).opacity(0.5), radius: 8, x: 0, y: 0)
                    .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.progress)
            }
        }
        .frame(height: 8)
    }

    // MARK: - Controls

    private var controlsView: some View {
        HStack(spacing: 24) {
            // Previous button
            Button {
                HapticManager.impact(.light)
                viewModel.previousCard()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(viewModel.currentIndex > 0 ? AppTheme.textPrimary : AppTheme.textTertiary)
                    .frame(width: 56, height: 56)
                    .glassBackground(cornerRadius: 28)
            }
            .disabled(viewModel.currentIndex == 0)

            // Cards remaining indicator
            VStack(spacing: 4) {
                ZStack {
                    // Background ring
                    Circle()
                        .stroke(AppTheme.surface, lineWidth: 4)
                        .frame(width: 70, height: 70)

                    // Progress ring
                    Circle()
                        .trim(from: 0, to: viewModel.progress)
                        .stroke(deckColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 70, height: 70)
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.progress)

                    // Counter
                    VStack(spacing: 0) {
                        Text("\(viewModel.cardsRemaining)")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(AppTheme.textPrimary)
                            .contentTransition(.numericText())
                    }
                }

                Text("remaining")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.textTertiary)
            }

            // Next button
            Button {
                HapticManager.impact(.light)
                viewModel.nextCard()
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(deckColor)
                    .clipShape(Circle())
                    .shadow(color: Color(hex: viewModel.deck.colorHex).opacity(0.5), radius: 15, x: 0, y: 8)
            }
        }
    }
}

// MARK: - Study Particle

struct StudyParticle: Identifiable {
    let id = UUID()
    let x: CGFloat
    let y: CGFloat
    let size: CGFloat
    let opacity: Double
}

#Preview {
    let deck = Deck(title: "Spanish Vocabulary", colorHex: "#667EEA")
    deck.cards = [
        Card(title: "Hola", frontContent: "Hola\n\nA friendly greeting", backContent: "Hello\n\nUsed to greet someone"),
        Card(title: "Adios", frontContent: "Adios", backContent: "Goodbye"),
        Card(title: "Gracias", frontContent: "Gracias", backContent: "Thank you"),
    ]
    return CardStudySessionView(deck: deck)
}
