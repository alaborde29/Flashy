import SwiftUI

struct ProfileView: View {
    @Environment(\.dismiss) private var dismiss

    let authService: FirebaseAuthService

    @State private var displayName: String = ""
    @State private var isEditing = false
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showDeleteConfirmation = false
    @State private var showSignOutConfirmation = false

    var body: some View {
        ZStack {
            // Background
            AppTheme.background
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header
                    headerSection
                        .padding(.top, 20)

                    // User card
                    if let user = authService.currentUser {
                        userCard(user: user)
                    }

                    // Stats section
                    statsSection

                    // Actions
                    actionsSection

                    // Danger zone
                    dangerZone
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 120)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            displayName = authService.currentUser?.displayName ?? ""
        }
        .confirmationDialog("Sign Out", isPresented: $showSignOutConfirmation) {
            Button("Sign Out", role: .destructive) {
                Task {
                    await signOut()
                }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to sign out?")
        }
        .confirmationDialog("Delete Account", isPresented: $showDeleteConfirmation) {
            Button("Delete Account", role: .destructive) {
                Task {
                    await deleteAccount()
                }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This action cannot be undone. All your data will be permanently deleted.")
        }
    }

    // MARK: - Header Section

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Profile")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(AppTheme.textPrimary)

                Text("Manage your account")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
            }

            Spacer()

            // Edit button
            Button {
                HapticManager.selection()
                if isEditing {
                    Task {
                        await saveChanges()
                    }
                } else {
                    displayName = authService.currentUser?.displayName ?? ""
                    isEditing = true
                }
            } label: {
                Text(isEditing ? "Save" : "Edit")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(isEditing ? .white : AppTheme.accent)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        Group {
                            if isEditing {
                                AppTheme.primaryGradient
                            } else {
                                AppTheme.surface
                            }
                        }
                    )
                    .clipShape(Capsule())
            }
            .disabled(isLoading)
        }
    }

    // MARK: - User Card

    private func userCard(user: User) -> some View {
        VStack(spacing: 20) {
            // Avatar
            ZStack {
                Circle()
                    .fill(AppTheme.primaryGradient)
                    .frame(width: 100, height: 100)
                    .shadow(color: AppTheme.primary.opacity(0.5), radius: 20, x: 0, y: 10)

                Text(user.displayName?.prefix(1).uppercased() ?? user.email.prefix(1).uppercased())
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(.white)
            }

            // Name
            VStack(spacing: 8) {
                if isEditing {
                    GlassTextField(
                        placeholder: "Display Name",
                        text: $displayName,
                        icon: "person"
                    )
                } else {
                    Text(user.displayName ?? "No name set")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(AppTheme.textPrimary)
                }

                Text(user.email)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
            }

            // Error message
            if let errorMessage {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                    Text(errorMessage)
                }
                .font(.caption)
                .foregroundStyle(AppTheme.error)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(AppTheme.error.opacity(0.15))
                .clipShape(Capsule())
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .glassBackground(cornerRadius: 24)
    }

    // MARK: - Stats Section

    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Activity")
                .font(.headline)
                .foregroundStyle(AppTheme.textSecondary)
                .padding(.leading, 4)

            HStack(spacing: 12) {
                ProfileStatCard(
                    icon: "rectangle.stack.fill",
                    value: "12",
                    label: "Decks",
                    color: AppTheme.primary
                )

                ProfileStatCard(
                    icon: "doc.text.fill",
                    value: "156",
                    label: "Cards",
                    color: AppTheme.accent
                )

                ProfileStatCard(
                    icon: "flame.fill",
                    value: "7",
                    label: "Day Streak",
                    color: AppTheme.warning
                )
            }
        }
    }

    // MARK: - Actions Section

    private var actionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Settings")
                .font(.headline)
                .foregroundStyle(AppTheme.textSecondary)
                .padding(.leading, 4)

            VStack(spacing: 1) {
                ProfileActionRow(
                    icon: "bell.fill",
                    title: "Notifications",
                    color: AppTheme.accent
                ) {
                    // TODO: Notifications settings
                }

                ProfileActionRow(
                    icon: "cloud.fill",
                    title: "Sync Settings",
                    color: AppTheme.primary
                ) {
                    // TODO: Sync settings
                }

                ProfileActionRow(
                    icon: "questionmark.circle.fill",
                    title: "Help & Support",
                    color: AppTheme.success
                ) {
                    // TODO: Help
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    // MARK: - Danger Zone

    private var dangerZone: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Account")
                .font(.headline)
                .foregroundStyle(AppTheme.textSecondary)
                .padding(.leading, 4)

            VStack(spacing: 12) {
                // Sign out button
                Button {
                    HapticManager.impact(.medium)
                    showSignOutConfirmation = true
                } label: {
                    HStack {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .font(.system(size: 18))
                        Text("Sign Out")
                            .font(.headline)
                        Spacer()
                    }
                    .foregroundStyle(AppTheme.warning)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(AppTheme.warning.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(AppTheme.warning.opacity(0.3), lineWidth: 1)
                    )
                }

                // Delete account button
                Button {
                    HapticManager.impact(.heavy)
                    showDeleteConfirmation = true
                } label: {
                    HStack {
                        Image(systemName: "trash.fill")
                            .font(.system(size: 18))
                        Text("Delete Account")
                            .font(.headline)
                        Spacer()
                    }
                    .foregroundStyle(AppTheme.error)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(AppTheme.error.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(AppTheme.error.opacity(0.3), lineWidth: 1)
                    )
                }

                Text("Deleting your account will permanently remove all your data including decks and cards.")
                    .font(.caption)
                    .foregroundStyle(AppTheme.textTertiary)
                    .padding(.horizontal, 4)
            }
        }
    }

    // MARK: - Actions

    private func saveChanges() async {
        isLoading = true
        errorMessage = nil

        do {
            try await authService.updateDisplayName(displayName)
            HapticManager.success()
            isEditing = false
        } catch {
            errorMessage = error.localizedDescription
            HapticManager.error()
        }

        isLoading = false
    }

    private func signOut() async {
        do {
            try await authService.signOut()
            HapticManager.success()
        } catch {
            errorMessage = error.localizedDescription
            HapticManager.error()
        }
    }

    private func deleteAccount() async {
        isLoading = true
        do {
            try await authService.deleteAccount()
            HapticManager.success()
        } catch {
            errorMessage = error.localizedDescription
            HapticManager.error()
        }
        isLoading = false
    }
}

// MARK: - Profile Stat Card

struct ProfileStatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text(value)
                .font(.title2.weight(.bold))
                .foregroundStyle(AppTheme.textPrimary)

            Text(label)
                .font(.caption)
                .foregroundStyle(AppTheme.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .glassBackground(cornerRadius: 16)
    }
}

// MARK: - Profile Action Row

struct ProfileActionRow: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: {
            HapticManager.selection()
            action()
        }) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(color.opacity(0.2))
                        .frame(width: 36, height: 36)

                    Image(systemName: icon)
                        .font(.system(size: 16))
                        .foregroundStyle(color)
                }

                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.textPrimary)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppTheme.textTertiary)
            }
            .padding()
            .background(AppTheme.surface)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ProfileView(authService: FirebaseAuthService())
}
