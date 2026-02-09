import SwiftUI

struct StudyCompleteView: View {
    let cardsStudied: Int
    let deckTitle: String
    let colorHex: String
    let onRestart: () -> Void
    let onDone: () -> Void

    @State private var animationPhase = 0
    @State private var confettiParticles: [ConfettiParticle] = []
    @State private var showStats = false
    @State private var confettiAnimating = false

    var gradient: LinearGradient {
        deckGradient(for: colorHex)
    }

    var body: some View {
        ZStack {
            // Confetti layer
            confettiLayer

            // Main content
            VStack(spacing: 0) {
                Spacer()

                // Celebration badge
                celebrationBadge
                    .padding(.bottom, 32)

                // Title
                VStack(spacing: 12) {
                    Text("Session Complete!")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(AppTheme.textPrimary)
                        .opacity(animationPhase >= 1 ? 1 : 0)
                        .offset(y: animationPhase >= 1 ? 0 : 20)

                    Text("Well done! Keep up the momentum")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                        .opacity(animationPhase >= 1 ? 1 : 0)
                }
                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.3), value: animationPhase)

                // Stats cards
                statsSection
                    .padding(.top, 40)
                    .padding(.horizontal, 20)

                Spacer()

                // Action buttons
                actionButtons
                    .padding(.horizontal, 20)
                    .padding(.bottom, 50)
            }
        }
        .onAppear {
            startAnimations()
            generateConfetti()
            HapticManager.success()
        }
    }

    // MARK: - Celebration Badge

    private var celebrationBadge: some View {
        ZStack {
            // Outer glow ring
            Circle()
                .fill(Color(hex: colorHex).opacity(0.1))
                .frame(width: 180, height: 180)
                .scaleEffect(animationPhase >= 1 ? 1.1 : 0.5)
                .opacity(animationPhase >= 1 ? 1 : 0)
                .animation(
                    .spring(response: 0.8, dampingFraction: 0.6),
                    value: animationPhase
                )

            // Middle ring
            Circle()
                .fill(Color(hex: colorHex).opacity(0.2))
                .frame(width: 140, height: 140)
                .scaleEffect(animationPhase >= 1 ? 1 : 0.5)
                .animation(
                    .spring(response: 0.7, dampingFraction: 0.6).delay(0.1),
                    value: animationPhase
                )

            // Inner gradient circle
            Circle()
                .fill(gradient)
                .frame(width: 100, height: 100)
                .scaleEffect(animationPhase >= 1 ? 1 : 0.5)
                .shadow(color: Color(hex: colorHex).opacity(0.6), radius: 30, x: 0, y: 10)
                .animation(
                    .spring(response: 0.6, dampingFraction: 0.6).delay(0.2),
                    value: animationPhase
                )

            // Checkmark
            Image(systemName: "checkmark")
                .font(.system(size: 44, weight: .bold))
                .foregroundStyle(.white)
                .scaleEffect(animationPhase >= 1 ? 1 : 0)
                .animation(
                    .spring(response: 0.5, dampingFraction: 0.5).delay(0.4),
                    value: animationPhase
                )
        }
    }

    // MARK: - Stats Section

    private var statsSection: some View {
        HStack(spacing: 16) {
            // Cards studied
            StatCard(
                icon: "rectangle.stack.fill",
                value: "\(cardsStudied)",
                label: "Cards Studied",
                color: Color(hex: colorHex)
            )
            .opacity(showStats ? 1 : 0)
            .offset(y: showStats ? 0 : 20)
            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.5), value: showStats)

            // Deck
            StatCard(
                icon: "folder.fill",
                value: deckTitle,
                label: "Deck",
                color: AppTheme.accent,
                isText: true
            )
            .opacity(showStats ? 1 : 0)
            .offset(y: showStats ? 0 : 20)
            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.6), value: showStats)
        }
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
                HapticManager.impact(.medium)
                onRestart()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 16, weight: .semibold))
                    Text("Study Again")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryButtonStyle(gradient: gradient))
            .opacity(showStats ? 1 : 0)
            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.7), value: showStats)

            Button {
                HapticManager.impact(.light)
                onDone()
            } label: {
                Text("Done")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(SecondaryButtonStyle())
            .opacity(showStats ? 1 : 0)
            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.8), value: showStats)
        }
    }

    // MARK: - Confetti Layer

    private var confettiLayer: some View {
        GeometryReader { geo in
            ForEach(confettiParticles) { particle in
                ConfettiPiece(
                    particle: particle,
                    geoSize: geo.size,
                    isAnimating: confettiAnimating
                )
            }
        }
        .ignoresSafeArea()
    }

    // MARK: - Helpers

    private func startAnimations() {
        withAnimation {
            animationPhase = 1
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            showStats = true
        }
    }

    private func generateConfetti() {
        let colors: [Color] = [
            Color(hex: colorHex),
            AppTheme.accent,
            AppTheme.success,
            Color(hex: "#FFD700"),
            Color(hex: "#FF6B6B")
        ]

        confettiParticles = (0..<50).map { _ in
            ConfettiParticle(
                x: CGFloat.random(in: 0...1),
                finalY: CGFloat.random(in: 0.6...1.4),
                size: CGFloat.random(in: 8...14),
                color: colors.randomElement()!,
                rotation: Double.random(in: 0...360),
                rotationSpeed: Double.random(in: 180...720) * (Bool.random() ? 1 : -1),
                opacity: Double.random(in: 0.7...1.0),
                duration: Double.random(in: 2.0...4.0),
                delay: Double.random(in: 0...0.8),
                horizontalDrift: CGFloat.random(in: -0.15...0.15),
                type: ConfettiType.allCases.randomElement()!
            )
        }

        // Trigger confetti animation after particles are created
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            confettiAnimating = true
        }
    }
}

// MARK: - Confetti Piece (handles individual animation)

struct ConfettiPiece: View {
    let particle: ConfettiParticle
    let geoSize: CGSize
    let isAnimating: Bool

    @State private var currentRotation: Double = 0
    @State private var isVisible = true

    var body: some View {
        ConfettiShape(type: particle.type)
            .fill(particle.color)
            .frame(width: particle.size, height: particle.size)
            .rotationEffect(.degrees(currentRotation))
            .position(
                x: (particle.x + (isAnimating ? particle.horizontalDrift : 0)) * geoSize.width,
                y: isAnimating ? particle.finalY * geoSize.height : -20
            )
            .opacity(isVisible ? particle.opacity : 0)
            .animation(
                .easeOut(duration: particle.duration).delay(particle.delay),
                value: isAnimating
            )
            .onAppear {
                currentRotation = particle.rotation
            }
            .onChange(of: isAnimating) { _, animating in
                if animating {
                    // Continuous rotation animation
                    withAnimation(
                        .linear(duration: particle.duration)
                        .delay(particle.delay)
                    ) {
                        currentRotation = particle.rotation + particle.rotationSpeed
                    }

                    // Fade out near end
                    DispatchQueue.main.asyncAfter(deadline: .now() + particle.delay + particle.duration * 0.7) {
                        withAnimation(.easeOut(duration: particle.duration * 0.3)) {
                            isVisible = false
                        }
                    }
                }
            }
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    var isText: Bool = false

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            if isText {
                Text(value)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.textPrimary)
                    .lineLimit(1)
            } else {
                Text(value)
                    .font(.title.weight(.bold))
                    .foregroundStyle(AppTheme.textPrimary)
            }

            Text(label)
                .font(.caption)
                .foregroundStyle(AppTheme.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .glassBackground(cornerRadius: 20)
    }
}

// MARK: - Confetti Types

enum ConfettiType: CaseIterable {
    case circle
    case square
    case triangle
}

struct ConfettiShape: Shape {
    let type: ConfettiType

    func path(in rect: CGRect) -> Path {
        switch type {
        case .circle:
            return Circle().path(in: rect)
        case .square:
            return Rectangle().path(in: rect)
        case .triangle:
            var path = Path()
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
            return path
        }
    }
}

struct ConfettiParticle: Identifiable {
    let id = UUID()
    let x: CGFloat
    let finalY: CGFloat
    let size: CGFloat
    let color: Color
    let rotation: Double
    let rotationSpeed: Double
    let opacity: Double
    let duration: Double
    let delay: Double
    let horizontalDrift: CGFloat
    let type: ConfettiType
}

#Preview {
    ZStack {
        AppTheme.background
            .ignoresSafeArea()

        StudyCompleteView(
            cardsStudied: 15,
            deckTitle: "Spanish Vocabulary",
            colorHex: "#667EEA",
            onRestart: {},
            onDone: {}
        )
    }
}
