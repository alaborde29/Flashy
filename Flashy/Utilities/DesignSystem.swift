import SwiftUI

// MARK: - App Theme

enum AppTheme {
    // Primary gradient colors
    static let primaryGradient = LinearGradient(
        colors: [Color(hex: "#667EEA"), Color(hex: "#764BA2")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let secondaryGradient = LinearGradient(
        colors: [Color(hex: "#F093FB"), Color(hex: "#F5576C")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let accentGradient = LinearGradient(
        colors: [Color(hex: "#4FACFE"), Color(hex: "#00F2FE")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let darkGradient = LinearGradient(
        colors: [Color(hex: "#0F0C29"), Color(hex: "#302B63"), Color(hex: "#24243E")],
        startPoint: .top,
        endPoint: .bottom
    )

    static let surfaceGradient = LinearGradient(
        colors: [Color(hex: "#1A1A2E"), Color(hex: "#16213E")],
        startPoint: .top,
        endPoint: .bottom
    )

    // Solid colors
    static let background = Color(hex: "#0A0A0F")
    static let surface = Color(hex: "#1A1A2E")
    static let surfaceLight = Color(hex: "#252542")
    static let primary = Color(hex: "#667EEA")
    static let secondary = Color(hex: "#F093FB")
    static let accent = Color(hex: "#4FACFE")
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.7)
    static let textTertiary = Color.white.opacity(0.4)

    // Status colors
    static let success = Color(hex: "#43E97B")
    static let warning = Color(hex: "#FFA726")
    static let error = Color(hex: "#FF5252")

    // Deck color palettes (vibrant gradients)
    static let deckGradients: [(start: Color, end: Color)] = [
        (Color(hex: "#667EEA"), Color(hex: "#764BA2")), // Purple
        (Color(hex: "#F093FB"), Color(hex: "#F5576C")), // Pink
        (Color(hex: "#4FACFE"), Color(hex: "#00F2FE")), // Cyan
        (Color(hex: "#43E97B"), Color(hex: "#38F9D7")), // Green
        (Color(hex: "#FA709A"), Color(hex: "#FEE140")), // Sunset
        (Color(hex: "#A8EDEA"), Color(hex: "#FED6E3")), // Pastel
        (Color(hex: "#FF9A9E"), Color(hex: "#FECFEF")), // Rose
        (Color(hex: "#667EEA"), Color(hex: "#43E97B")), // Ocean
    ]

    static let deckColorHexPairs: [(start: String, end: String)] = [
        ("#667EEA", "#764BA2"),
        ("#F093FB", "#F5576C"),
        ("#4FACFE", "#00F2FE"),
        ("#43E97B", "#38F9D7"),
        ("#FA709A", "#FEE140"),
        ("#A8EDEA", "#FED6E3"),
        ("#FF9A9E", "#FECFEF"),
        ("#667EEA", "#43E97B"),
    ]
}

// MARK: - Custom View Modifiers

struct GlassBackground: ViewModifier {
    var cornerRadius: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
                    .background(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(Color.white.opacity(0.05))
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.3), Color.white.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
    }
}

struct NeumorphicBackground: ViewModifier {
    var cornerRadius: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(AppTheme.surface)
                    .shadow(color: Color.black.opacity(0.5), radius: 10, x: 5, y: 5)
                    .shadow(color: Color.white.opacity(0.05), radius: 10, x: -5, y: -5)
            )
    }
}

struct FloatingCard: ViewModifier {
    var cornerRadius: CGFloat = 24

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(AppTheme.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.3), radius: 20, x: 0, y: 10)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    var gradient: LinearGradient = AppTheme.primaryGradient

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.vertical, 16)
            .padding(.horizontal, 32)
            .background(gradient)
            .clipShape(Capsule())
            .shadow(color: AppTheme.primary.opacity(0.5), radius: configuration.isPressed ? 5 : 15, x: 0, y: configuration.isPressed ? 2 : 8)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.vertical, 16)
            .padding(.horizontal, 32)
            .background(
                Capsule()
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.5), Color.white.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2
                    )
            )
            .background(Capsule().fill(Color.white.opacity(0.1)))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

struct GlowingIconStyle: ViewModifier {
    let color: Color

    func body(content: Content) -> some View {
        content
            .foregroundStyle(color)
            .shadow(color: color.opacity(0.8), radius: 10)
            .shadow(color: color.opacity(0.5), radius: 20)
    }
}

// MARK: - View Extensions

extension View {
    func glassBackground(cornerRadius: CGFloat = 20) -> some View {
        modifier(GlassBackground(cornerRadius: cornerRadius))
    }

    func neumorphicBackground(cornerRadius: CGFloat = 20) -> some View {
        modifier(NeumorphicBackground(cornerRadius: cornerRadius))
    }

    func floatingCard(cornerRadius: CGFloat = 24) -> some View {
        modifier(FloatingCard(cornerRadius: cornerRadius))
    }

    func glowingIcon(color: Color) -> some View {
        modifier(GlowingIconStyle(color: color))
    }

    func shimmer() -> some View {
        modifier(ShimmerEffect())
    }
}

// MARK: - Shimmer Effect

struct ShimmerEffect: ViewModifier {
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geo in
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0),
                            Color.white.opacity(0.3),
                            Color.white.opacity(0)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geo.size.width * 2)
                    .offset(x: -geo.size.width + phase * geo.size.width * 2)
                }
            )
            .mask(content)
            .onAppear {
                withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
    }
}

// MARK: - Animated Gradient Background

struct AnimatedGradientBackground: View {
    @State private var animateGradient = false

    let colors: [Color]

    init(colors: [Color] = [Color(hex: "#667EEA"), Color(hex: "#764BA2"), Color(hex: "#F093FB")]) {
        self.colors = colors
    }

    var body: some View {
        LinearGradient(
            colors: colors,
            startPoint: animateGradient ? .topLeading : .bottomLeading,
            endPoint: animateGradient ? .bottomTrailing : .topTrailing
        )
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 5).repeatForever(autoreverses: true)) {
                animateGradient.toggle()
            }
        }
    }
}

// MARK: - Particle Effect Background

struct ParticleBackground: View {
    let particleCount: Int

    init(particleCount: Int = 30) {
        self.particleCount = particleCount
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<particleCount, id: \.self) { index in
                    ParticleView(
                        size: geo.size,
                        delay: Double(index) * 0.1
                    )
                }
            }
        }
    }
}

struct ParticleView: View {
    let size: CGSize
    let delay: Double

    @State private var position: CGPoint = .zero
    @State private var opacity: Double = 0

    var body: some View {
        Circle()
            .fill(Color.white)
            .frame(width: CGFloat.random(in: 2...6))
            .position(position)
            .opacity(opacity)
            .onAppear {
                position = CGPoint(
                    x: CGFloat.random(in: 0...size.width),
                    y: size.height + 20
                )

                withAnimation(.easeOut(duration: Double.random(in: 8...15)).delay(delay).repeatForever(autoreverses: false)) {
                    position = CGPoint(
                        x: position.x + CGFloat.random(in: -100...100),
                        y: -20
                    )
                }

                withAnimation(.easeInOut(duration: 2).delay(delay).repeatForever(autoreverses: true)) {
                    opacity = Double.random(in: 0.1...0.4)
                }
            }
    }
}

// MARK: - Gradient Helper

func deckGradient(for colorHex: String) -> LinearGradient {
    // Find matching gradient pair or create one from single color
    if let pair = AppTheme.deckColorHexPairs.first(where: { $0.start == colorHex }) {
        return LinearGradient(
            colors: [Color(hex: pair.start), Color(hex: pair.end)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    // Fallback: create gradient from single color
    let baseColor = Color(hex: colorHex)
    return LinearGradient(
        colors: [baseColor, baseColor.opacity(0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
