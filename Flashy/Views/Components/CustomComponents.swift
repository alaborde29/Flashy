import SwiftUI

// MARK: - Custom Text Field

struct GlassTextField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String? = nil
    var isSecure: Bool = false

    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: 12) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundStyle(isFocused ? AppTheme.accent : AppTheme.textSecondary)
                    .frame(width: 24)
            }

            if isSecure {
                SecureField(placeholder, text: $text)
                    .focused($isFocused)
            } else {
                TextField(placeholder, text: $text)
                    .focused($isFocused)
            }
        }
        .foregroundStyle(AppTheme.textPrimary)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppTheme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    isFocused ? AppTheme.accent : Color.white.opacity(0.1),
                    lineWidth: isFocused ? 2 : 1
                )
        )
        .animation(.easeInOut(duration: 0.2), value: isFocused)
    }
}

// MARK: - Gradient Icon Button

struct GradientIconButton: View {
    let icon: String
    let gradient: LinearGradient
    let size: CGFloat
    let action: () -> Void

    init(
        icon: String,
        gradient: LinearGradient = AppTheme.primaryGradient,
        size: CGFloat = 56,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.gradient = gradient
        self.size = size
        self.action = action
    }

    var body: some View {
        Button(action: {
            HapticManager.impact(.medium)
            action()
        }) {
            Image(systemName: icon)
                .font(.system(size: size * 0.4, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: size, height: size)
                .background(gradient)
                .clipShape(Circle())
                .shadow(color: AppTheme.primary.opacity(0.5), radius: 15, x: 0, y: 8)
        }
    }
}

// MARK: - Stat Badge

struct StatBadge: View {
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                Text(value)
                    .font(.title3.weight(.bold))
            }
            .foregroundStyle(color)

            Text(label)
                .font(.caption)
                .foregroundStyle(AppTheme.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .glassBackground(cornerRadius: 16)
    }
}

// MARK: - Progress Ring

struct ProgressRing: View {
    let progress: Double
    let lineWidth: CGFloat
    let gradient: LinearGradient
    let size: CGFloat

    init(
        progress: Double,
        lineWidth: CGFloat = 8,
        gradient: LinearGradient = AppTheme.primaryGradient,
        size: CGFloat = 80
    ) {
        self.progress = progress
        self.lineWidth = lineWidth
        self.gradient = gradient
        self.size = size
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.1), lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(gradient, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: progress)

            Text("\(Int(progress * 100))%")
                .font(.system(size: size * 0.2, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.textPrimary)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Tag Chip

struct TagChip: View {
    let text: String
    let color: Color
    var onTap: (() -> Void)? = nil

    var body: some View {
        Button(action: { onTap?() }) {
            Text(text)
                .font(.caption.weight(.medium))
                .foregroundStyle(color)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(color.opacity(0.2))
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .disabled(onTap == nil)
    }
}

// MARK: - Animated Counter

struct AnimatedCounter: View {
    let value: Int
    let font: Font
    let color: Color

    @State private var displayedValue: Int = 0

    var body: some View {
        Text("\(displayedValue)")
            .font(font)
            .foregroundStyle(color)
            .contentTransition(.numericText())
            .onChange(of: value) { _, newValue in
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    displayedValue = newValue
                }
            }
            .onAppear {
                displayedValue = value
            }
    }
}

// MARK: - Loading View

struct LoadingView: View {
    @State private var isAnimating = false

    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                ForEach(0..<3) { index in
                    Circle()
                        .stroke(
                            AppTheme.primaryGradient,
                            lineWidth: 3
                        )
                        .frame(width: 50 + CGFloat(index) * 20)
                        .opacity(0.3 - Double(index) * 0.1)
                        .rotationEffect(.degrees(isAnimating ? 360 : 0))
                        .animation(
                            .linear(duration: 2 - Double(index) * 0.3)
                            .repeatForever(autoreverses: false),
                            value: isAnimating
                        )
                }
            }
            .frame(width: 100, height: 100)

            Text("Loading...")
                .font(.subheadline)
                .foregroundStyle(AppTheme.textSecondary)
        }
        .onAppear {
            isAnimating = true
        }
    }
}

// MARK: - Empty State

struct ModernEmptyState: View {
    let icon: String
    let title: String
    let subtitle: String
    var buttonTitle: String? = nil
    var buttonAction: (() -> Void)? = nil

    @State private var isAnimating = false

    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(AppTheme.primary.opacity(0.1))
                    .frame(width: 120, height: 120)
                    .scaleEffect(isAnimating ? 1.1 : 1)
                    .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: isAnimating)

                Circle()
                    .fill(AppTheme.primary.opacity(0.2))
                    .frame(width: 90, height: 90)

                Image(systemName: icon)
                    .font(.system(size: 40))
                    .foregroundStyle(AppTheme.primary)
            }

            VStack(spacing: 8) {
                Text(title)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(AppTheme.textPrimary)

                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }

            if let buttonTitle, let buttonAction {
                Button(buttonTitle, action: buttonAction)
                    .buttonStyle(PrimaryButtonStyle())
            }
        }
        .padding()
        .onAppear {
            isAnimating = true
        }
    }
}

// MARK: - Deck Card (for grid)

struct DeckCard: View {
    let deck: Deck
    let onTap: () -> Void

    @State private var isPressed = false

    var gradient: LinearGradient {
        deckGradient(for: deck.colorHex)
    }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                // Top area - banner image or gradient
                ZStack(alignment: .topTrailing) {
                    if let imageData = deck.imageData, let uiImage = UIImage(data: imageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 100)
                            .clipped()
                            .overlay(
                                LinearGradient(
                                    colors: [.clear, .black.opacity(0.3)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                    } else {
                        gradient
                            .frame(height: 100)
                    }

                    // Card count badge
                    Text("\(deck.cards.count)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                        .padding(12)
                }

                // Content area
                VStack(alignment: .leading, spacing: 8) {
                    Image(systemName: deck.iconName ?? "rectangle.stack.fill")
                        .font(.title2)
                        .foregroundStyle(Color(hex: deck.colorHex))
                        .padding(10)
                        .background(Color(hex: deck.colorHex).opacity(0.2))
                        .clipShape(Circle())

                    Text(deck.title)
                        .font(.headline)
                        .foregroundStyle(AppTheme.textPrimary)
                        .lineLimit(2)

                    if let description = deck.descriptionText, !description.isEmpty {
                        Text(description)
                            .font(.caption)
                            .foregroundStyle(AppTheme.textTertiary)
                            .lineLimit(2)
                    }

                    Spacer(minLength: 0)

                    // Tags (if any)
                    if !deck.tags.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 4) {
                                ForEach(deck.tags.prefix(2), id: \.self) { tag in
                                    Text("#\(tag)")
                                        .font(.caption2)
                                        .foregroundStyle(Color(hex: deck.colorHex))
                                }
                            }
                        }
                    }

                    HStack {
                        Image(systemName: "rectangle.stack")
                            .font(.caption2)
                        Text("\(deck.cards.count) cards")
                            .font(.caption)
                    }
                    .foregroundStyle(AppTheme.textSecondary)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.surface)
            }
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.2), radius: 15, x: 0, y: 8)
            .scaleEffect(isPressed ? 0.96 : 1)
        }
        .buttonStyle(.plain)
        .pressEvents {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
            }
        } onRelease: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = false
            }
        }
    }
}

// MARK: - Press Events Modifier

struct PressEventsModifier: ViewModifier {
    var onPress: () -> Void
    var onRelease: () -> Void

    func body(content: Content) -> some View {
        content
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in onPress() }
                    .onEnded { _ in onRelease() }
            )
    }
}

extension View {
    func pressEvents(onPress: @escaping () -> Void, onRelease: @escaping () -> Void) -> some View {
        modifier(PressEventsModifier(onPress: onPress, onRelease: onRelease))
    }
}

// MARK: - Custom Navigation Bar

struct CustomNavBar: View {
    let title: String
    var subtitle: String? = nil
    var leadingAction: (() -> Void)? = nil
    var leadingIcon: String? = nil
    var trailingAction: (() -> Void)? = nil
    var trailingIcon: String? = nil

    var body: some View {
        HStack {
            if let leadingAction, let leadingIcon {
                Button(action: leadingAction) {
                    Image(systemName: leadingIcon)
                        .font(.title3)
                        .foregroundStyle(AppTheme.textPrimary)
                        .frame(width: 44, height: 44)
                        .background(AppTheme.surface)
                        .clipShape(Circle())
                }
            } else {
                Spacer().frame(width: 44)
            }

            Spacer()

            VStack(spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)

                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(AppTheme.textTertiary)
                }
            }

            Spacer()

            if let trailingAction, let trailingIcon {
                Button(action: trailingAction) {
                    Image(systemName: trailingIcon)
                        .font(.title3)
                        .foregroundStyle(AppTheme.textPrimary)
                        .frame(width: 44, height: 44)
                        .background(AppTheme.surface)
                        .clipShape(Circle())
                }
            } else {
                Spacer().frame(width: 44)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
}
