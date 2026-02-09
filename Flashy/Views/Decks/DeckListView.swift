import SwiftUI
import PhotosUI

struct DeckListView: View {
    @Environment(\.dependencyContainer) private var container
    @Environment(\.appRouter) private var router

    @State private var viewModel: DeckListViewModel?
    @State private var showingNewDeckSheet = false
    @State private var searchText = ""

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var filteredDecks: [Deck] {
        guard let viewModel else { return [] }
        if searchText.isEmpty {
            return viewModel.decks
        }
        return viewModel.decks.filter {
            $0.title.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        ZStack {
            // Background
            AppTheme.background
                .ignoresSafeArea()

            // Content
            ScrollView {
                VStack(spacing: 24) {
                    headerSection

                    searchBar

                    if let viewModel {
                        if viewModel.isLoading && viewModel.decks.isEmpty {
                            LoadingView()
                                .frame(maxWidth: .infinity)
                                .padding(.top, 60)
                        } else if viewModel.decks.isEmpty {
                            ModernEmptyState(
                                icon: "rectangle.stack.badge.plus",
                                title: "No Decks Yet",
                                subtitle: "Create your first deck and start your learning journey",
                                buttonTitle: "Create Deck"
                            ) {
                                showingNewDeckSheet = true
                            }
                            .padding(.top, 40)
                        } else if filteredDecks.isEmpty {
                            ModernEmptyState(
                                icon: "magnifyingglass",
                                title: "No Results",
                                subtitle: "Try a different search term"
                            )
                            .padding(.top, 40)
                        } else {
                            deckGrid
                        }
                    }
                }
                .padding(.bottom, 100)
            }
            .refreshable {
                await viewModel?.loadDecks()
            }

            // Floating Action Button
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    GradientIconButton(icon: "plus", size: 64) {
                        showingNewDeckSheet = true
                    }
                    .padding(.trailing, 24)
                    .padding(.bottom, 100)
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showingNewDeckSheet) {
            if let container {
                DeckEditorSheet(deck: nil)
                    .environment(\.dependencyContainer, container)
            }
        }
        .task {
            if viewModel == nil, let container {
                viewModel = DeckListViewModel(deckRepository: container.deckRepository)
            }
            await viewModel?.loadDecks()
        }
        .onChange(of: showingNewDeckSheet) { _, newValue in
            if !newValue {
                Task {
                    await viewModel?.loadDecks()
                }
            }
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("My Decks")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(AppTheme.textPrimary)

                    Text("\(viewModel?.decks.count ?? 0) decks ready to study")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                }

                Spacer()

                // Stats summary
                if let viewModel, !viewModel.decks.isEmpty {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("\(totalCards)")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(AppTheme.accent)
                        Text("total cards")
                            .font(.caption)
                            .foregroundStyle(AppTheme.textTertiary)
                    }
                    .padding(12)
                    .glassBackground(cornerRadius: 12)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
    }

    private var totalCards: Int {
        viewModel?.decks.reduce(0) { $0 + $1.cards.count } ?? 0
    }

    private var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppTheme.textSecondary)

            TextField("Search decks...", text: $searchText)
                .foregroundStyle(AppTheme.textPrimary)

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(AppTheme.textTertiary)
                }
            }
        }
        .padding()
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
        .padding(.horizontal, 20)
    }

    private var deckGrid: some View {
        LazyVGrid(columns: columns, spacing: 16) {
            ForEach(filteredDecks, id: \.id) { deck in
                DeckCard(deck: deck) {
                    router?.navigate(to: .deckDetail(deck))
                }
                .contextMenu {
                    Button {
                        router?.navigate(to: .deckDetail(deck))
                    } label: {
                        Label("Open", systemImage: "folder")
                    }

                    Button(role: .destructive) {
                        Task {
                            await viewModel?.deleteDeck(deck)
                        }
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Deck Editor Sheet

struct DeckEditorSheet: View {
    @Environment(\.dependencyContainer) private var container
    @Environment(\.dismiss) private var dismiss

    @State private var viewModel: DeckEditorViewModel?
    @State private var selectedGradientIndex = 0

    let deck: Deck?

    var body: some View {
        ZStack {
            AppTheme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text(deck == nil ? "New Deck" : "Edit Deck")
                            .font(.title.weight(.bold))
                            .foregroundStyle(AppTheme.textPrimary)

                        Text("Create a collection for your flashcards")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    .padding(.top, 24)

                    // Preview Card
                    if let viewModel {
                        deckPreview(viewModel: viewModel)
                    }

                    // Form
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
                            Text("Save Deck")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(PrimaryButtonStyle(gradient: currentGradient))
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
                viewModel = DeckEditorViewModel(deckRepository: container.deckRepository, deck: deck)
                if let deck, let index = AppTheme.deckColorHexPairs.firstIndex(where: { $0.start == deck.colorHex }) {
                    selectedGradientIndex = index
                }
            }
        }
        .onChange(of: viewModel?.selectedPhotoItem) {
            Task {
                await viewModel?.loadSelectedPhoto()
            }
        }
    }

    private var currentGradient: LinearGradient {
        let pair = AppTheme.deckColorHexPairs[selectedGradientIndex]
        return LinearGradient(
            colors: [Color(hex: pair.start), Color(hex: pair.end)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private func deckPreview(viewModel: DeckEditorViewModel) -> some View {
        VStack(spacing: 16) {
            ZStack {
                if let imageData = viewModel.imageData, let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 120)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(.black.opacity(0.3))
                        )
                        .overlay {
                            VStack(spacing: 8) {
                                Image(systemName: viewModel.iconName ?? "rectangle.stack.fill")
                                    .font(.title)
                                    .foregroundStyle(.white)

                                Text(viewModel.title.isEmpty ? "Deck Title" : viewModel.title)
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                            }
                        }
                } else {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(currentGradient)
                        .frame(height: 120)
                        .overlay {
                            VStack(spacing: 8) {
                                Image(systemName: viewModel.iconName ?? "rectangle.stack.fill")
                                    .font(.largeTitle)
                                    .foregroundStyle(.white)

                                Text(viewModel.title.isEmpty ? "Deck Title" : viewModel.title)
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                            }
                        }
                }
            }
            .shadow(color: Color(hex: AppTheme.deckColorHexPairs[selectedGradientIndex].start).opacity(0.5), radius: 20, x: 0, y: 10)
        }
        .padding(.horizontal, 40)
    }

    private func formSection(viewModel: DeckEditorViewModel) -> some View {
        VStack(spacing: 20) {
            // Cover Image Section
            coverImageSection(viewModel: viewModel)

            // Title
            VStack(alignment: .leading, spacing: 8) {
                Text("Title")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.textSecondary)

                GlassTextField(
                    placeholder: "Enter deck title",
                    text: Binding(
                        get: { viewModel.title },
                        set: { viewModel.title = $0 }
                    ),
                    icon: "textformat"
                )
            }

            // Description
            VStack(alignment: .leading, spacing: 8) {
                Text("Description (Optional)")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.textSecondary)

                GlassTextField(
                    placeholder: "What's this deck about?",
                    text: Binding(
                        get: { viewModel.descriptionText },
                        set: { viewModel.descriptionText = $0 }
                    ),
                    icon: "text.alignleft"
                )
            }

            // Tags Section
            tagsSection(viewModel: viewModel)

            // Icon Selection
            iconPickerSection(viewModel: viewModel)

            // Color Selection (only if no cover image)
            if viewModel.imageData == nil {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Color Theme")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AppTheme.textSecondary)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(0..<AppTheme.deckColorHexPairs.count, id: \.self) { index in
                                let pair = AppTheme.deckColorHexPairs[index]
                                let gradient = LinearGradient(
                                    colors: [Color(hex: pair.start), Color(hex: pair.end)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )

                                Button {
                                    selectedGradientIndex = index
                                    viewModel.selectedColorHex = pair.start
                                    HapticManager.selection()
                                } label: {
                                    Circle()
                                        .fill(gradient)
                                        .frame(width: 50, height: 50)
                                        .overlay {
                                            if selectedGradientIndex == index {
                                                Circle()
                                                    .stroke(Color.white, lineWidth: 3)
                                                Image(systemName: "checkmark")
                                                    .font(.caption.bold())
                                                    .foregroundStyle(.white)
                                            }
                                        }
                                        .shadow(color: Color(hex: pair.start).opacity(0.5), radius: selectedGradientIndex == index ? 10 : 0)
                                }
                            }
                        }
                        .padding(.horizontal, 4)
                    }
                }
            }
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Icon Picker Section

    private static let availableIcons = [
        "rectangle.stack.fill", "book.fill", "brain.head.profile", "lightbulb.fill",
        "globe.americas.fill", "graduationcap.fill", "pencil.and.outline", "text.book.closed.fill",
        "character.book.closed.fill", "function", "sum", "percent", "number",
        "atom", "leaf.fill", "pawprint.fill", "heart.fill",
        "star.fill", "bolt.fill", "flame.fill", "music.note",
        "paintbrush.fill", "camera.fill", "gamecontroller.fill", "sportscourt.fill",
        "dumbbell.fill", "fork.knife", "airplane", "car.fill",
        "building.2.fill", "house.fill", "flag.fill", "mappin.circle.fill"
    ]

    private func iconPickerSection(viewModel: DeckEditorViewModel) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Icon")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.textSecondary)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 6), spacing: 12) {
                ForEach(Self.availableIcons, id: \.self) { iconName in
                    let isSelected = viewModel.iconName == iconName ||
                        (viewModel.iconName == nil && iconName == "rectangle.stack.fill")

                    Button {
                        viewModel.iconName = iconName
                        HapticManager.selection()
                    } label: {
                        Image(systemName: iconName)
                            .font(.title3)
                            .foregroundStyle(isSelected ? .white : Color(hex: AppTheme.deckColorHexPairs[selectedGradientIndex].start))
                            .frame(width: 44, height: 44)
                            .background(
                                isSelected
                                    ? AnyShapeStyle(currentGradient)
                                    : AnyShapeStyle(Color(hex: AppTheme.deckColorHexPairs[selectedGradientIndex].start).opacity(0.15))
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(isSelected ? Color.white.opacity(0.3) : Color.clear, lineWidth: 2)
                            )
                    }
                }
            }
        }
    }

    // MARK: - Cover Image Section

    private func coverImageSection(viewModel: DeckEditorViewModel) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Cover Image (Optional)")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.textSecondary)

            if viewModel.imageData != nil {
                Button {
                    viewModel.removeImage()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "trash")
                        Text("Remove Cover Image")
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.error)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(AppTheme.error.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(AppTheme.error.opacity(0.3), lineWidth: 1)
                    )
                }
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
                        Text("Add Cover Image")
                            .font(.subheadline.weight(.medium))
                    }
                    .foregroundStyle(AppTheme.accent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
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

    // MARK: - Tags Section

    private func tagsSection(viewModel: DeckEditorViewModel) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Tags")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.textSecondary)

                Spacer()

                Text("\(viewModel.tags.count)/5")
                    .font(.caption)
                    .foregroundStyle(AppTheme.textTertiary)
            }

            // Existing tags
            if !viewModel.tags.isEmpty {
                FlowLayout(spacing: 8) {
                    ForEach(viewModel.tags, id: \.self) { tag in
                        HStack(spacing: 6) {
                            Text("#\(tag)")
                                .font(.caption.weight(.medium))

                            Button {
                                viewModel.removeTag(tag)
                                HapticManager.selection()
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.caption)
                            }
                        }
                        .foregroundStyle(Color(hex: AppTheme.deckColorHexPairs[selectedGradientIndex].start))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color(hex: AppTheme.deckColorHexPairs[selectedGradientIndex].start).opacity(0.2))
                        .clipShape(Capsule())
                    }
                }
            }

            // Add new tag
            if viewModel.tags.count < 5 {
                HStack(spacing: 12) {
                    TextField("Add a tag...", text: Binding(
                        get: { viewModel.newTag },
                        set: { viewModel.newTag = $0 }
                    ))
                    .foregroundStyle(AppTheme.textPrimary)
                    .padding()
                    .background(AppTheme.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    )
                    .onSubmit {
                        viewModel.addTag()
                    }

                    Button {
                        viewModel.addTag()
                        HapticManager.selection()
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(currentGradient)
                    }
                    .disabled(viewModel.newTag.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

// MARK: - Flow Layout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.width ?? 0, subviews: subviews, spacing: spacing)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x,
                                      y: bounds.minY + result.positions[index].y),
                         proposal: .unspecified)
        }
    }

    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var rowHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)

                if x + size.width > maxWidth && x > 0 {
                    x = 0
                    y += rowHeight + spacing
                    rowHeight = 0
                }

                positions.append(CGPoint(x: x, y: y))
                rowHeight = max(rowHeight, size.height)
                x += size.width + spacing
            }

            self.size = CGSize(width: maxWidth, height: y + rowHeight)
        }
    }
}

#Preview {
    NavigationStack {
        DeckListView()
    }
}
