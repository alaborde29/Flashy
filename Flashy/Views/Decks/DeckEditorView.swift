import SwiftUI

struct DeckEditorView: View {
    @Environment(\.dependencyContainer) private var container
    @Environment(\.dismiss) private var dismiss

    @State private var viewModel: DeckEditorViewModel?

    let deck: Deck?

    var body: some View {
        Group {
            if let viewModel {
                formView(viewModel: viewModel)
            } else {
                ProgressView()
            }
        }
        .navigationTitle(deck == nil ? "New Deck" : "Edit Deck")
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
                viewModel = DeckEditorViewModel(deckRepository: container.deckRepository, deck: deck)
            }
        }
    }

    @ViewBuilder
    private func formView(viewModel: DeckEditorViewModel) -> some View {
        Form {
            Section("Title") {
                TextField("Deck title", text: Binding(
                    get: { viewModel.title },
                    set: { viewModel.title = $0 }
                ))
            }

            Section("Description (Optional)") {
                TextField("Description", text: Binding(
                    get: { viewModel.descriptionText },
                    set: { viewModel.descriptionText = $0 }
                ), axis: .vertical)
                .lineLimit(3...6)
            }

            Section("Color") {
                ColorPickerGrid(selectedHex: Binding(
                    get: { viewModel.selectedColorHex },
                    set: { viewModel.selectedColorHex = $0 }
                ))
            }

            if let errorMessage = viewModel.errorMessage {
                Section {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
        }
    }
}

struct ColorPickerGrid: View {
    @Binding var selectedHex: String

    private let columns = [
        GridItem(.adaptive(minimum: 44), spacing: 12)
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(Color.deckColorHexes, id: \.self) { hex in
                Circle()
                    .fill(Color(hex: hex))
                    .frame(width: 44, height: 44)
                    .overlay {
                        if selectedHex == hex {
                            Circle()
                                .strokeBorder(.white, lineWidth: 3)
                            Image(systemName: "checkmark")
                                .font(.caption.bold())
                                .foregroundStyle(.white)
                        }
                    }
                    .onTapGesture {
                        selectedHex = hex
                        HapticManager.selection()
                    }
            }
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    NavigationStack {
        DeckEditorView(deck: nil)
    }
}
