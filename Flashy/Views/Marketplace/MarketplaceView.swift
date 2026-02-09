import SwiftUI

struct MarketplaceView: View {
    @Environment(\.dependencyContainer) private var container

    @State private var viewModel: MarketplaceViewModel?
    @State private var selectedCategory: String? = nil

    private let categories = ["All", "Languages", "Science", "Math", "History", "Technology", "Arts"]

    var body: some View {
        ZStack {
            // Background
            AppTheme.background
                .ignoresSafeArea()

            if let viewModel {
                contentView(viewModel: viewModel)
            } else {
                LoadingView()
            }
        }
        .task {
            if viewModel == nil, let container,
               let authService = container.authService as? FirebaseAuthService {
                viewModel = MarketplaceViewModel(
                    firebaseDeckRepository: FirebaseDeckRepository(),
                    localDeckRepository: container.deckRepository,
                    cardRepository: container.cardRepository,
                    authService: authService
                )
            }
            await viewModel?.loadPublicDecks()
        }
    }

    @ViewBuilder
    private func contentView(viewModel: MarketplaceViewModel) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                // Header
                headerSection

                // Search bar
                searchSection(viewModel: viewModel)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)

                // Category filters
                categoryFilters
                    .padding(.bottom, 24)

                // Content
                if viewModel.isLoading {
                    loadingSection
                } else if viewModel.displayedDecks.isEmpty {
                    emptyStateView(viewModel: viewModel)
                        .padding(.top, 60)
                } else {
                    deckGrid(viewModel: viewModel)
                }
            }
            .padding(.bottom, 100)
        }
        .refreshable {
            await viewModel.loadPublicDecks()
        }
        .overlay {
            if viewModel.isDownloading {
                downloadingOverlay
            }
        }
        .overlay {
            // Toast notifications
            VStack {
                Spacer()

                if let error = viewModel.errorMessage {
                    ToastView(message: error, type: .error)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 120)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                                viewModel.errorMessage = nil
                            }
                        }
                }

                if let success = viewModel.successMessage {
                    ToastView(message: success, type: .success)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 120)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                                viewModel.successMessage = nil
                            }
                        }
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.errorMessage)
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.successMessage)
        }
    }

    // MARK: - Header Section

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Discover")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(AppTheme.textPrimary)

                    Text("Find decks created by the community")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                }

                Spacer()

                // Globe icon
                ZStack {
                    Circle()
                        .fill(AppTheme.primaryGradient)
                        .frame(width: 50, height: 50)

                    Image(systemName: "globe.americas.fill")
                        .font(.title3)
                        .foregroundStyle(.white)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 24)
    }

    // MARK: - Search Section

    private func searchSection(viewModel: MarketplaceViewModel) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppTheme.textSecondary)

            TextField("Search decks, tags...", text: Binding(
                get: { viewModel.searchQuery },
                set: { viewModel.searchQuery = $0 }
            ))
            .foregroundStyle(AppTheme.textPrimary)
            .autocorrectionDisabled()
            .onSubmit {
                Task {
                    await viewModel.search()
                }
            }

            if !viewModel.searchQuery.isEmpty {
                Button {
                    viewModel.clearSearch()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(AppTheme.textTertiary)
                }
            }

            if viewModel.isSearching {
                ProgressView()
                    .tint(AppTheme.accent)
                    .scaleEffect(0.8)
            }
        }
        .padding()
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }

    // MARK: - Category Filters

    private var categoryFilters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(categories, id: \.self) { category in
                    CategoryChip(
                        title: category,
                        isSelected: selectedCategory == category || (selectedCategory == nil && category == "All")
                    ) {
                        HapticManager.selection()
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            selectedCategory = category == "All" ? nil : category
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }

    // MARK: - Loading Section

    private var loadingSection: some View {
        VStack(spacing: 16) {
            ForEach(0..<3, id: \.self) { _ in
                SkeletonDeckCard()
            }
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Empty State

    private func emptyStateView(viewModel: MarketplaceViewModel) -> some View {
        ModernEmptyState(
            icon: viewModel.searchQuery.isEmpty ? "globe.americas" : "magnifyingglass",
            title: viewModel.searchQuery.isEmpty ? "No Public Decks" : "No Results",
            subtitle: viewModel.searchQuery.isEmpty
                ? "Be the first to share your knowledge!"
                : "Try a different search term or category"
        )
    }

    // MARK: - Deck Grid

    private func deckGrid(viewModel: MarketplaceViewModel) -> some View {
        LazyVStack(spacing: 16) {
            ForEach(viewModel.displayedDecks, id: \.id) { deck in
                MarketplaceDeckCard(
                    deck: deck,
                    currentUserId: viewModel.currentUserId
                ) {
                    HapticManager.impact(.medium)
                    Task {
                        await viewModel.downloadDeck(deck)
                    }
                } onLike: {
                    Task {
                        await viewModel.toggleLike(for: deck)
                    }
                } onTagTap: { tag in
                    HapticManager.selection()
                    Task {
                        await viewModel.searchByTag(tag)
                    }
                }
            }
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Downloading Overlay

    private var downloadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                // Animated download icon
                ZStack {
                    Circle()
                        .fill(AppTheme.primaryGradient)
                        .frame(width: 80, height: 80)
                        .shadow(color: AppTheme.primary.opacity(0.5), radius: 20, x: 0, y: 10)

                    Image(systemName: "arrow.down")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundStyle(.white)
                }

                Text("Downloading...")
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)

                Text("Adding deck to your library")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
            }
            .padding(40)
            .glassBackground(cornerRadius: 24)
        }
    }
}

// MARK: - Category Chip

struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(isSelected ? .white : AppTheme.textSecondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    Group {
                        if isSelected {
                            AppTheme.primaryGradient
                        } else {
                            AppTheme.surface
                        }
                    }
                )
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isSelected ? Color.clear : Color.white.opacity(0.1), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Marketplace Deck Card

struct MarketplaceDeckCard: View {
    let deck: DeckDTO
    let currentUserId: String?
    let onDownload: () -> Void
    let onLike: () -> Void
    let onTagTap: (String) -> Void

    @State private var isPressed = false

    var gradient: LinearGradient {
        deckGradient(for: deck.colorHex)
    }

    var isLiked: Bool {
        guard let userId = currentUserId else { return false }
        return deck.likedByUserIds.contains(userId)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header with gradient or image
            ZStack(alignment: .topLeading) {
                // Banner image or gradient
                if let imageURL = deck.imageURL, !imageURL.isEmpty {
                    AsyncImage(url: URL(string: imageURL)) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(height: 120)
                                .clipped()
                                .overlay(
                                    LinearGradient(
                                        colors: [.clear, .black.opacity(0.4)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                        case .failure(_):
                            gradient
                                .frame(height: 120)
                        case .empty:
                            gradient
                                .frame(height: 120)
                                .overlay(ProgressView().tint(.white))
                        @unknown default:
                            gradient
                                .frame(height: 120)
                        }
                    }
                } else {
                    gradient
                        .frame(height: 120)
                }

                // Stats badges
                HStack {
                    // Like button
                    Button {
                        onLike()
                        HapticManager.impact(.light)
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: isLiked ? "heart.fill" : "heart")
                                .foregroundStyle(isLiked ? AppTheme.error : .white)
                            Text("\(deck.likeCount)")
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                    }

                    Spacer()

                    // Download count badge
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.down.circle.fill")
                        Text("\(deck.downloadCount)")
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.ultraThinMaterial)
                    .clipShape(Capsule())
                }
                .padding(12)

                // Icon
                ZStack {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .frame(width: 56, height: 56)

                    Image(systemName: deck.iconName ?? "rectangle.stack.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                }
                .offset(x: 16, y: 92)
            }

            // Content
            VStack(alignment: .leading, spacing: 12) {
                // Title and author
                VStack(alignment: .leading, spacing: 4) {
                    Text(deck.title)
                        .font(.headline)
                        .foregroundStyle(AppTheme.textPrimary)
                        .lineLimit(1)

                    if let authorName = deck.authorName {
                        HStack(spacing: 4) {
                            Image(systemName: "person.circle.fill")
                                .font(.caption2)
                            Text(authorName)
                        }
                        .font(.caption)
                        .foregroundStyle(AppTheme.textSecondary)
                    }
                }
                .padding(.top, 32)

                // Description
                if let description = deck.descriptionText, !description.isEmpty {
                    Text(description)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                        .lineLimit(2)
                }

                // Tags
                if !deck.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(deck.tags, id: \.self) { tag in
                                TagChip(
                                    text: "#\(tag)",
                                    color: Color(hex: deck.colorHex)
                                ) {
                                    onTagTap(tag)
                                }
                            }
                        }
                    }
                }

                // Stats and download button
                HStack(spacing: 16) {
                    // Card count
                    HStack(spacing: 6) {
                        Image(systemName: "rectangle.stack")
                            .font(.caption)
                        Text("\(deck.cardCount) cards")
                            .font(.caption)
                    }
                    .foregroundStyle(AppTheme.textTertiary)

                    Spacer()

                    // Download button
                    Button {
                        onDownload()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 14))
                            Text("Add")
                                .font(.subheadline.weight(.semibold))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(gradient)
                        .clipShape(Capsule())
                        .shadow(color: Color(hex: deck.colorHex).opacity(0.4), radius: 10, x: 0, y: 5)
                    }
                }
            }
            .padding(16)
            .background(AppTheme.surface)
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.2), radius: 15, x: 0, y: 8)
        .scaleEffect(isPressed ? 0.98 : 1)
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

// MARK: - Skeleton Deck Card

struct SkeletonDeckCard: View {
    @State private var isAnimating = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Shimmer header
            Rectangle()
                .fill(AppTheme.surfaceLight)
                .frame(height: 100)

            VStack(alignment: .leading, spacing: 12) {
                // Title skeleton
                RoundedRectangle(cornerRadius: 4)
                    .fill(AppTheme.surfaceLight)
                    .frame(width: 150, height: 20)
                    .padding(.top, 32)

                // Description skeleton
                VStack(alignment: .leading, spacing: 6) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(AppTheme.surfaceLight)
                        .frame(height: 14)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(AppTheme.surfaceLight)
                        .frame(width: 200, height: 14)
                }

                // Tags skeleton
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: 10)
                            .fill(AppTheme.surfaceLight)
                            .frame(width: 60, height: 24)
                    }
                }
            }
            .padding(16)
            .background(AppTheme.surface)
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .opacity(isAnimating ? 0.5 : 1)
        .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: isAnimating)
        .onAppear {
            isAnimating = true
        }
    }
}

// MARK: - Toast View

struct ToastView: View {
    let message: String
    let type: ToastType

    enum ToastType {
        case success, error

        var icon: String {
            switch self {
            case .success: return "checkmark.circle.fill"
            case .error: return "exclamationmark.triangle.fill"
            }
        }

        var color: Color {
            switch self {
            case .success: return AppTheme.success
            case .error: return AppTheme.error
            }
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: type.icon)
                .foregroundStyle(type.color)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(AppTheme.textPrimary)

            Spacer()
        }
        .padding()
        .glassBackground(cornerRadius: 12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(type.color.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    MarketplaceView()
}
