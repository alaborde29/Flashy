import SwiftUI
import PhotosUI

struct CardEditorView: View {
    @Environment(\.dependencyContainer) private var container
    @Environment(\.dismiss) private var dismiss

    @State private var viewModel: CardEditorViewModel?

    let card: Card?
    let deck: Deck

    var body: some View {
        Group {
            if let viewModel {
                formView(viewModel: viewModel)
            } else {
                ProgressView()
            }
        }
        .navigationTitle(card == nil ? "New Card" : "Edit Card")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    Task {
                        if let viewModel, await viewModel.save() {
                            dismiss()
                        }
                    }
                }
                .disabled(viewModel?.isValid != true || viewModel?.isSaving == true)
            }
        }
        .task {
            if viewModel == nil, let container {
                viewModel = CardEditorViewModel(cardRepository: container.cardRepository, card: card, deck: deck)
            }
        }
    }

    @ViewBuilder
    private func formView(viewModel: CardEditorViewModel) -> some View {
        Form {
            Section("Title") {
                TextField("Card title", text: Binding(
                    get: { viewModel.title },
                    set: { viewModel.title = $0 }
                ))
            }

            Section {
                TextField("Front content", text: Binding(
                    get: { viewModel.frontContent },
                    set: { viewModel.frontContent = $0 }
                ), axis: .vertical)
                .lineLimit(4...8)
            } header: {
                Text("Front")
            } footer: {
                characterCountFooter(
                    count: viewModel.frontCharacterCount,
                    isOverLimit: viewModel.isFrontOverLimit
                )
            }

            Section {
                TextField("Back content", text: Binding(
                    get: { viewModel.backContent },
                    set: { viewModel.backContent = $0 }
                ), axis: .vertical)
                .lineLimit(4...8)
            } header: {
                Text("Back")
            } footer: {
                characterCountFooter(
                    count: viewModel.backCharacterCount,
                    isOverLimit: viewModel.isBackOverLimit
                )
            }

            Section("Image (Optional)") {
                if let imageData = viewModel.imageData, let uiImage = UIImage(data: imageData) {
                    VStack(spacing: 12) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 200)
                            .clipShape(RoundedRectangle(cornerRadius: 12))

                        Button(role: .destructive) {
                            viewModel.removeImage()
                        } label: {
                            Label("Remove Image", systemImage: "trash")
                        }
                    }
                } else {
                    PhotosPicker(selection: Binding(
                        get: { viewModel.selectedPhotoItem },
                        set: { viewModel.selectedPhotoItem = $0 }
                    ), matching: .images) {
                        Label("Add Image", systemImage: "photo.badge.plus")
                    }
                }
            }
            .onChange(of: viewModel.selectedPhotoItem) {
                Task {
                    await viewModel.loadSelectedPhoto()
                }
            }

            if let errorMessage = viewModel.errorMessage {
                Section {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
        }
    }

    private func characterCountFooter(count: Int, isOverLimit: Bool) -> some View {
        HStack {
            Spacer()
            Text("\(count)/\(Card.contentMaxLength)")
                .font(.caption)
                .foregroundStyle(isOverLimit ? .red : .secondary)
        }
    }
}

#Preview {
    NavigationStack {
        CardEditorView(card: nil, deck: Deck(title: "Test", colorHex: "#007AFF"))
    }
}
