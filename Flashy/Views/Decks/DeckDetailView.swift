import SwiftUI
import PhotosUI

struct DeckDetailView: View {
    @Environment(\.dependencyContainer) private var container
    @Environment(\.dismiss) private var dismiss

    @State private var viewModel: DeckDetailViewModel?
    @State private var showingEditDeck = false
    @State private var showingNewCard = false
    @State private var showingStudySession = false
    @State private var showingShareOptions = false
    @State private var isPublishing = false
    @State private var shareError: String?

    let deck: Deck

    var gradient: LinearGradient {
        deckGradient(for: deck.colorHex)
    }

    var body: some View {
        ZStack {
            AppTheme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    heroHeader

                    if let viewModel {
                        contentSection(viewModel: viewModel)
                    }
                }
                .padding(.bottom, 140)
            }
            .ignoresSafeArea(edges: .top)
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 0) {
                    studyButton
                }
                .background(
                    LinearGradient(
                        colors: [AppTheme.background.opacity(0), AppTheme.background],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 40)
                    .offset(y: -40),
                    alignment: .top
                )
            }

            // Floating Add Button
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    GradientIconButton(icon: "plus", gradient: gradient, size: 56) {
                        showingNewCard = true
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 120)
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showingEditDeck) {
            if let container {
                DeckEditorSheet(deck: deck)
                    .environment(\.dependencyContainer, container)
            }
        }
        .sheet(isPresented: $showingNewCard) {
            if let container {
                CardEditorSheet(card: nil, deck: deck)
                    .environment(\.dependencyContainer, container)
            }
        }
        .fullScreenCover(isPresented: $showingStudySession) {
            if let container {
                CardStudySessionView(deck: deck)
                    .environment(\.dependencyContainer, container)
            }
        }
        .confirmationDialog("Share to Marketplace", isPresented: $showingShareOptions) {
            Button("Share Publicly") {
                Task { await publishDeck() }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will make your deck visible to everyone.")
        }
        .alert("Error", isPresented: .constant(shareError != nil)) {
            Button("OK") { shareError = nil }
        } message: {
            if let error = shareError {
                Text(error)
            }
        }
        .task {
            if viewModel == nil, let container {
                viewModel = DeckDetailViewModel(deck: deck, cardRepository: container.cardRepository)
            }
            await viewModel?.loadCards()
        }
        .onChange(of: showingNewCard) { _, newValue in
            if !newValue {
                Task { await viewModel?.loadCards() }
            }
        }
        .onChange(of: showingEditDeck) { _, newValue in
            if !newValue {
                Task { await viewModel?.loadCards() }
            }
        }
    }

    private var heroHeader: some View {
        ZStack(alignment: .top) {
            // Gradient background or image
            if let imageData = deck.imageData, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 280)
                    .clipped()
                    .overlay(
                        LinearGradient(
                            colors: [.black.opacity(0.3), AppTheme.background],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            } else {
                gradient
                    .frame(height: 280)
                    .overlay(
                        LinearGradient(
                            colors: [.clear, AppTheme.background],
                            startPoint: .center,
                            endPoint: .bottom
                        )
                    )
            }

            VStack(spacing: 0) {
                // Navigation bar - reduced top padding
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(width: 40, height: 40)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }

                    Spacer()

                    Menu {
                        Button {
                            showingEditDeck = true
                        } label: {
                            Label("Edit Deck", systemImage: "pencil")
                        }

                        if deck.isPublic {
                            Button {
                                Task { await unpublishDeck() }
                            } label: {
                                Label("Remove from Marketplace", systemImage: "globe.badge.chevron.backward")
                            }
                        } else {
                            Button {
                                showingShareOptions = true
                            } label: {
                                Label("Share to Marketplace", systemImage: "globe")
                            }
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(width: 40, height: 40)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 50)

                Spacer()

                // Deck info
                VStack(spacing: 12) {
                    // Icon (only show if no image)
                    if deck.imageData == nil {
                        ZStack {
                            Circle()
                                .fill(.ultraThinMaterial)
                                .frame(width: 70, height: 70)

                            Image(systemName: deck.iconName ?? "rectangle.stack.fill")
                                .font(.title)
                                .foregroundStyle(.white)
                        }
                        .shadow(color: .black.opacity(0.3), radius: 20)
                    }

                    VStack(spacing: 6) {
                        Text(deck.title)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)

                        if let description = deck.descriptionText, !description.isEmpty {
                            Text(description)
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.8))
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                        }
                    }
                    .padding(.horizontal, 40)

                    // Tags
                    if !deck.tags.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(deck.tags, id: \.self) { tag in
                                    Text("#\(tag)")
                                        .font(.caption.weight(.medium))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(.ultraThinMaterial)
                                        .clipShape(Capsule())
                                }
                            }
                            .padding(.horizontal, 40)
                        }
                    }
                }
                .padding(.bottom, 30)
            }
            .frame(height: 280)
        }
    }

    @ViewBuilder
    private func contentSection(viewModel: DeckDetailViewModel) -> some View {
        VStack(spacing: 24) {
            // Stats row
            HStack(spacing: 16) {
                StatBadge(
                    value: "\(viewModel.cards.count)",
                    label: "Cards",
                    icon: "rectangle.stack",
                    color: Color(hex: deck.colorHex)
                )

                StatBadge(
                    value: deck.isPublic ? "Public" : "Private",
                    label: "Visibility",
                    icon: deck.isPublic ? "globe" : "lock",
                    color: deck.isPublic ? AppTheme.accent : AppTheme.textSecondary
                )
            }
            .padding(.horizontal, 20)

            // Cards section
            if viewModel.isLoading && viewModel.cards.isEmpty {
                LoadingView()
                    .padding(.top, 40)
            } else if viewModel.cards.isEmpty {
                ModernEmptyState(
                    icon: "rectangle.badge.plus",
                    title: "No Cards Yet",
                    subtitle: "Add your first card to this deck",
                    buttonTitle: "Add Card"
                ) {
                    showingNewCard = true
                }
                .padding(.top, 20)
            } else {
                cardsList(viewModel: viewModel)
            }
        }
    }

    private func cardsList(viewModel: DeckDetailViewModel) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Cards")
                .font(.title3.weight(.bold))
                .foregroundStyle(AppTheme.textPrimary)
                .padding(.horizontal, 20)

            LazyVStack(spacing: 12) {
                ForEach(viewModel.cards, id: \.id) { card in
                    ModernCardRow(card: card, deck: deck) {
                        Task { await viewModel.loadCards() }
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private var studyButton: some View {
        Button {
            showingStudySession = true
            HapticManager.impact(.medium)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "play.fill")
                    .font(.title3)

                Text("Start Studying")
                    .font(.headline)

                Spacer()

                Text("\(deck.cards.count) cards")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.8))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 18)
            .background(gradient)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: Color(hex: deck.colorHex).opacity(0.5), radius: 20, x: 0, y: 10)
        }
        .disabled(deck.cards.isEmpty)
        .opacity(deck.cards.isEmpty ? 0.5 : 1)
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
    }

    private func publishDeck() async {
        guard let authService = container?.authService as? FirebaseAuthService,
              authService.isAuthenticated else {
            shareError = "Please sign in to share decks"
            return
        }

        isPublishing = true
        do {
            let firebaseRepo = FirebaseDeckRepository()

            if deck.firebaseId == nil {
                let firebaseId = try await firebaseRepo.createDeck(
                    deck,
                    userId: authService.currentUserId ?? "",
                    userName: authService.currentUser?.displayName
                )
                deck.firebaseId = firebaseId
            }

            try await firebaseRepo.publishDeck(deck)
            deck.isPublic = true
            try await container?.deckRepository.updateDeck(deck)
            HapticManager.notification(.success)
        } catch {
            shareError = error.localizedDescription
        }
        isPublishing = false
    }

    private func unpublishDeck() async {
        isPublishing = true
        do {
            let firebaseRepo = FirebaseDeckRepository()
            try await firebaseRepo.unpublishDeck(deck)
            deck.isPublic = false
            try await container?.deckRepository.updateDeck(deck)
            HapticManager.notification(.success)
        } catch {
            shareError = error.localizedDescription
        }
        isPublishing = false
    }
}

// MARK: - Modern Card Row

struct ModernCardRow: View {
    @Environment(\.dependencyContainer) private var container

    @State private var showingEditSheet = false
    @State private var isDuplicating = false
    @State private var isPressed = false

    let card: Card
    let deck: Deck
    var onUpdate: (() -> Void)?

    var body: some View {
        Button {
            showingEditSheet = true
        } label: {
            HStack(spacing: 16) {
                // Card preview
                if let imageData = card.imageData, let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 50, height: 50)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                } else {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(deckGradient(for: deck.colorHex))
                        .frame(width: 50, height: 50)
                        .overlay {
                            Text(String(card.title.prefix(1)).uppercased())
                                .font(.title3.weight(.bold))
                                .foregroundStyle(.white)
                        }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(card.title)
                        .font(.headline)
                        .foregroundStyle(AppTheme.textPrimary)
                        .lineLimit(1)

                    Text(card.frontContent)
                        .font(.caption)
                        .foregroundStyle(AppTheme.textSecondary)
                        .lineLimit(1)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(AppTheme.textTertiary)
            }
            .padding(16)
            .background(AppTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.05), lineWidth: 1)
            )
            .scaleEffect(isPressed ? 0.98 : 1)
        }
        .buttonStyle(.plain)
        .pressEvents {
            withAnimation(.spring(response: 0.3)) { isPressed = true }
        } onRelease: {
            withAnimation(.spring(response: 0.3)) { isPressed = false }
        }
        .contextMenu {
            Button {
                showingEditSheet = true
            } label: {
                Label("Edit", systemImage: "pencil")
            }

            Button {
                Task { await duplicateCard() }
            } label: {
                Label("Duplicate", systemImage: "doc.on.doc")
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            if let container {
                CardEditorSheet(card: card, deck: deck)
                    .environment(\.dependencyContainer, container)
            }
        }
        .onChange(of: showingEditSheet) { _, newValue in
            if !newValue { onUpdate?() }
        }
    }

    private func duplicateCard() async {
        guard let cardRepository = container?.cardRepository else { return }

        isDuplicating = true
        do {
            let duplicated = card.duplicate()
            try await cardRepository.createCard(duplicated, in: deck)
            HapticManager.notification(.success)
            onUpdate?()
        } catch {
            HapticManager.error()
        }
        isDuplicating = false
    }
}

// MARK: - Card Editor Sheet

struct CardEditorSheet: View {
    @Environment(\.dependencyContainer) private var container
    @Environment(\.dismiss) private var dismiss

    @State private var viewModel: CardEditorViewModel?

    let card: Card?
    let deck: Deck

    var body: some View {
        ZStack {
            AppTheme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text(card == nil ? "New Card" : "Edit Card")
                            .font(.title.weight(.bold))
                            .foregroundStyle(AppTheme.textPrimary)

                        Text("in \(deck.title)")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    .padding(.top, 24)

                    if let viewModel {
                        formSection(viewModel: viewModel)
                    }

                    // Buttons
                    VStack(spacing: 12) {
                        Button {
                            Task {
                                if let viewModel, await viewModel.save() {
                                    dismiss()
                                }
                            }
                        } label: {
                            Text("Save Card")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(PrimaryButtonStyle(gradient: deckGradient(for: deck.colorHex)))
                        .disabled(viewModel?.isValid != true)

                        Button("Cancel") {
                            dismiss()
                        }
                        .buttonStyle(SecondaryButtonStyle())
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .task {
            if viewModel == nil, let container {
                viewModel = CardEditorViewModel(cardRepository: container.cardRepository, card: card, deck: deck)
            }
        }
        .onChange(of: viewModel?.selectedPhotoItem) {
            Task {
                await viewModel?.loadSelectedPhoto()
            }
        }
    }

    private func formSection(viewModel: CardEditorViewModel) -> some View {
        VStack(spacing: 20) {
            // Title
            VStack(alignment: .leading, spacing: 8) {
                Text("Title")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.textSecondary)

                GlassTextField(
                    placeholder: "Card title",
                    text: Binding(get: { viewModel.title }, set: { viewModel.title = $0 }),
                    icon: "textformat"
                )
            }

            // Image Section
            imageSection(viewModel: viewModel)

            // Front (Question)
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(viewModel.isQuizCard ? "Question" : "Front")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AppTheme.textSecondary)

                    Spacer()

                    Text("\(viewModel.frontCharacterCount)/\(Card.contentMaxLength)")
                        .font(.caption)
                        .foregroundStyle(viewModel.isFrontOverLimit ? AppTheme.error : AppTheme.textTertiary)
                }

                TextEditor(text: Binding(get: { viewModel.frontContent }, set: { viewModel.frontContent = $0 }))
                    .scrollContentBackground(.hidden)
                    .foregroundStyle(AppTheme.textPrimary)
                    .frame(minHeight: 80)
                    .padding()
                    .background(AppTheme.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    )
            }

            // Quiz Mode Toggle
            quizToggleSection(viewModel: viewModel)

            // Back (Answer) - Only show if not quiz card
            if !viewModel.isQuizCard {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Back")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(AppTheme.textSecondary)

                        Spacer()

                        Text("\(viewModel.backCharacterCount)/\(Card.contentMaxLength)")
                            .font(.caption)
                            .foregroundStyle(viewModel.isBackOverLimit ? AppTheme.error : AppTheme.textTertiary)
                    }

                    TextEditor(text: Binding(get: { viewModel.backContent }, set: { viewModel.backContent = $0 }))
                        .scrollContentBackground(.hidden)
                        .foregroundStyle(AppTheme.textPrimary)
                        .frame(minHeight: 80)
                        .padding()
                        .background(AppTheme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                        )
                }
            }

            // Quiz Options - Only show if quiz card
            if viewModel.isQuizCard {
                quizOptionsSection(viewModel: viewModel)
            }
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Image Section

    private func imageSection(viewModel: CardEditorViewModel) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Image (Optional)")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.textSecondary)

            if let imageData = viewModel.imageData, let uiImage = UIImage(data: imageData) {
                ZStack(alignment: .topTrailing) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 150)
                        .clipShape(RoundedRectangle(cornerRadius: 16))

                    Button {
                        viewModel.removeImage()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.white)
                            .background(Circle().fill(AppTheme.error))
                    }
                    .offset(x: 8, y: -8)
                }
                .frame(maxWidth: .infinity)
            } else {
                PhotosPicker(
                    selection: Binding(
                        get: { viewModel.selectedPhotoItem },
                        set: { viewModel.selectedPhotoItem = $0 }
                    ),
                    matching: .images
                ) {
                    HStack(spacing: 12) {
                        Image(systemName: "photo.badge.plus")
                            .font(.title2)
                        Text("Add Image")
                            .font(.subheadline.weight(.medium))
                    }
                    .foregroundStyle(AppTheme.accent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                    .background(AppTheme.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(AppTheme.accent.opacity(0.3), lineWidth: 1)
                    )
                }
            }
        }
    }

    // MARK: - Quiz Toggle Section

    private func quizToggleSection(viewModel: CardEditorViewModel) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Quiz Card")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AppTheme.textPrimary)

                    Text("Multiple choice question")
                        .font(.caption)
                        .foregroundStyle(AppTheme.textTertiary)
                }

                Spacer()

                Toggle("", isOn: Binding(
                    get: { viewModel.isQuizCard },
                    set: { viewModel.isQuizCard = $0 }
                ))
                .tint(Color(hex: deck.colorHex))
            }
            .padding()
            .background(AppTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
        }
    }

    // MARK: - Quiz Options Section

    private func quizOptionsSection(viewModel: CardEditorViewModel) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Answer Options")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.textSecondary)

                Spacer()

                Text("\(viewModel.validQuizOptionsCount)/4 filled")
                    .font(.caption)
                    .foregroundStyle(AppTheme.textTertiary)
            }

            VStack(spacing: 10) {
                ForEach(0..<viewModel.quizOptions.count, id: \.self) { index in
                    HStack(spacing: 12) {
                        // Correct answer indicator
                        Button {
                            viewModel.correctAnswerIndex = index
                            HapticManager.selection()
                        } label: {
                            Image(systemName: viewModel.correctAnswerIndex == index ? "checkmark.circle.fill" : "circle")
                                .font(.title2)
                                .foregroundStyle(viewModel.correctAnswerIndex == index ? AppTheme.success : AppTheme.textTertiary)
                        }

                        // Option text field
                        TextField("Option \(index + 1)", text: Binding(
                            get: { viewModel.quizOptions[index] },
                            set: { viewModel.quizOptions[index] = $0 }
                        ))
                        .foregroundStyle(AppTheme.textPrimary)
                        .padding()
                        .background(AppTheme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(
                                    viewModel.correctAnswerIndex == index
                                        ? AppTheme.success.opacity(0.5)
                                        : Color.white.opacity(0.1),
                                    lineWidth: 1
                                )
                        )
                    }
                }
            }

            // Helper text
            HStack(spacing: 8) {
                Image(systemName: "info.circle")
                Text("Tap the circle to mark the correct answer")
            }
            .font(.caption)
            .foregroundStyle(AppTheme.textTertiary)
        }
    }
}

#Preview {
    DeckDetailView(deck: Deck(title: "Test Deck", colorHex: "#667EEA"))
}
