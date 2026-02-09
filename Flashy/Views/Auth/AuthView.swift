import SwiftUI

struct AuthView: View {
    @State private var isSignUp = false
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showForgotPassword = false
    @State private var logoAnimating = false

    let authService: FirebaseAuthService

    var body: some View {
        ZStack {
            // Background
            AppTheme.background
                .ignoresSafeArea()

            // Ambient orbs
            ambientBackground

            // Content
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Logo section
                    logoSection
                        .padding(.top, 60)
                        .padding(.bottom, 40)

                    // Auth mode toggle
                    authToggle
                        .padding(.bottom, 32)

                    // Form
                    formSection
                        .padding(.bottom, 24)

                    // Error message
                    if let errorMessage {
                        errorBanner(message: errorMessage)
                            .padding(.bottom, 16)
                    }

                    // Action button
                    actionButton
                        .padding(.bottom, 16)

                    // Forgot password
                    if !isSignUp {
                        forgotPasswordButton
                            .padding(.bottom, 32)
                    }

                    // Social divider
                    socialDivider
                        .padding(.bottom, 24)

                    // Social buttons
                    socialButtons
                        .padding(.bottom, 40)
                }
                .padding(.horizontal, 24)
            }
        }
        .alert("Reset Password", isPresented: $showForgotPassword) {
            TextField("Email", text: $email)
                .textContentType(.emailAddress)
                .keyboardType(.emailAddress)
            Button("Cancel", role: .cancel) { }
            Button("Send Reset Link") {
                Task {
                    await sendPasswordReset()
                }
            }
        } message: {
            Text("Enter your email address and we'll send you a link to reset your password.")
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                logoAnimating = true
            }
        }
    }

    // MARK: - Ambient Background

    private var ambientBackground: some View {
        ZStack {
            // Top orb
            Circle()
                .fill(AppTheme.primary.opacity(0.15))
                .frame(width: 300, height: 300)
                .blur(radius: 80)
                .offset(x: 100, y: -150)

            // Bottom orb
            Circle()
                .fill(AppTheme.accent.opacity(0.1))
                .frame(width: 250, height: 250)
                .blur(radius: 60)
                .offset(x: -100, y: 400)
        }
    }

    // MARK: - Logo Section

    private var logoSection: some View {
        VStack(spacing: 20) {
            // Animated logo
            ZStack {
                // Outer glow
                Circle()
                    .fill(AppTheme.primary.opacity(0.1))
                    .frame(width: 120, height: 120)
                    .scaleEffect(logoAnimating ? 1.1 : 1.0)

                // Inner circle
                Circle()
                    .fill(AppTheme.primaryGradient)
                    .frame(width: 90, height: 90)
                    .shadow(color: AppTheme.primary.opacity(0.5), radius: 20, x: 0, y: 10)

                // Icon
                Image(systemName: "rectangle.stack.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(.white)
            }

            // App name
            Text("Flashy")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(AppTheme.textPrimary)

            // Subtitle
            Text(isSignUp ? "Create an account to sync your decks" : "Welcome back! Sign in to continue")
                .font(.subheadline)
                .foregroundStyle(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Auth Toggle

    private var authToggle: some View {
        HStack(spacing: 0) {
            AuthToggleButton(
                title: "Sign In",
                isSelected: !isSignUp
            ) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    isSignUp = false
                    errorMessage = nil
                    confirmPassword = ""
                }
            }

            AuthToggleButton(
                title: "Sign Up",
                isSelected: isSignUp
            ) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    isSignUp = true
                    errorMessage = nil
                }
            }
        }
        .padding(4)
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Form Section

    private var formSection: some View {
        VStack(spacing: 16) {
            GlassTextField(
                placeholder: "Email",
                text: $email,
                icon: "envelope"
            )
            .textContentType(.emailAddress)
            .keyboardType(.emailAddress)
            .autocapitalization(.none)
            .autocorrectionDisabled()

            GlassTextField(
                placeholder: "Password",
                text: $password,
                icon: "lock",
                isSecure: true
            )
            .textContentType(isSignUp ? .newPassword : .password)

            if isSignUp {
                GlassTextField(
                    placeholder: "Confirm Password",
                    text: $confirmPassword,
                    icon: "lock.shield",
                    isSecure: true
                )
                .textContentType(.newPassword)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isSignUp)
    }

    // MARK: - Error Banner

    private func errorBanner(message: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(AppTheme.error)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(AppTheme.error)

            Spacer()
        }
        .padding()
        .background(AppTheme.error.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(AppTheme.error.opacity(0.3), lineWidth: 1)
        )
        .transition(.opacity.combined(with: .scale(scale: 0.95)))
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: errorMessage)
    }

    // MARK: - Action Button

    private var actionButton: some View {
        Button {
            HapticManager.impact(.medium)
            Task {
                await authenticate()
            }
        } label: {
            Group {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text(isSignUp ? "Create Account" : "Sign In")
                        .font(.headline)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PrimaryButtonStyle())
        .disabled(isLoading || !isFormValid)
        .opacity(isFormValid ? 1 : 0.6)
    }

    // MARK: - Forgot Password

    private var forgotPasswordButton: some View {
        Button {
            showForgotPassword = true
        } label: {
            Text("Forgot Password?")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.accent)
        }
    }

    // MARK: - Social Divider

    private var socialDivider: some View {
        HStack(spacing: 16) {
            Rectangle()
                .fill(AppTheme.surfaceLight)
                .frame(height: 1)

            Text("or continue with")
                .font(.caption)
                .foregroundStyle(AppTheme.textTertiary)

            Rectangle()
                .fill(AppTheme.surfaceLight)
                .frame(height: 1)
        }
    }

    // MARK: - Social Buttons

    private var socialButtons: some View {
        HStack(spacing: 16) {
            SocialSignInButton(
                icon: "apple.logo",
                label: "Apple",
                action: {
                    // Apple sign in - placeholder
                }
            )

            SocialSignInButton(
                icon: "g.circle.fill",
                label: "Google",
                action: {
                    // Google sign in - placeholder
                }
            )
        }
    }

    // MARK: - Validation

    private var isFormValid: Bool {
        let emailValid = !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let passwordValid = password.count >= 6

        if isSignUp {
            return emailValid && passwordValid && password == confirmPassword
        } else {
            return emailValid && passwordValid
        }
    }

    // MARK: - Actions

    private func authenticate() async {
        errorMessage = nil
        isLoading = true

        do {
            if isSignUp {
                guard password == confirmPassword else {
                    errorMessage = "Passwords do not match"
                    HapticManager.error()
                    isLoading = false
                    return
                }
                try await authService.signUp(email: email, password: password)
                HapticManager.success()
            } else {
                try await authService.signIn(email: email, password: password)
                HapticManager.success()
            }
        } catch let error as AuthError {
            errorMessage = error.localizedDescription
            HapticManager.error()
        } catch {
            errorMessage = error.localizedDescription
            HapticManager.error()
        }

        isLoading = false
    }

    private func sendPasswordReset() async {
        guard !email.isEmpty else {
            errorMessage = "Please enter your email address"
            return
        }

        isLoading = true
        do {
            try await authService.sendPasswordReset(to: email)
            errorMessage = "Password reset email sent!"
            HapticManager.success()
        } catch let error as AuthError {
            errorMessage = error.localizedDescription
            HapticManager.error()
        } catch {
            errorMessage = error.localizedDescription
            HapticManager.error()
        }
        isLoading = false
    }
}

// MARK: - Auth Toggle Button

struct AuthToggleButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: {
            HapticManager.selection()
            action()
        }) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isSelected ? .white : AppTheme.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    Group {
                        if isSelected {
                            AppTheme.primaryGradient
                        } else {
                            Color.clear
                        }
                    }
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Social Sign In Button

struct SocialSignInButton: View {
    let icon: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: {
            HapticManager.impact(.light)
            action()
        }) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.title3)
                Text(label)
                    .font(.subheadline.weight(.medium))
            }
            .foregroundStyle(AppTheme.textPrimary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .glassBackground(cornerRadius: 12)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    AuthView(authService: FirebaseAuthService())
}
