
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftUI
import SwiftData

struct CardDetailView: View, ErrorPresenting {
    @Bindable var deck: LocalDeck
    @Bindable var card: Flashcard
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(GlobalAlertManager.self) var globalAlertManager: GlobalAlertManager
    
    var frontFaceTokenBinding: Binding<String> {
        .init(get: { card.frontFace.token  ?? ""}, set: { card.frontFace.token = $0 })
    }
    
    var backFaceTokenBinding: Binding<String> {
        .init(get: { card.backFace.token ?? ""}, set: { card.backFace.token = $0 })
    }
    
    @State var showDiscardChangesAlert: Bool = false
    
    var isDirty: Bool {
        modelContext.changedModelsArray.contains(where: { $0.id == card.id })
    }
    
    var body: some View {
        Form {
            Section(header: Text("Front Face")) {
                TextField("Text", text: frontFaceTokenBinding)
                    .frame(height: 200)
            }

            Section(header: Text("Back Face")) {
                TextField("Text", text: backFaceTokenBinding)
                    .frame(height: 200)
            }
            
            
//            TagInputView(selectedTags: .init(get: {
//                print("get tags: \(card.tags ?? [])")
//                return card.tags ?? []
//            }, set: {
//                print("set tags: \($0)")
//                card.tags = $0
//            }))
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", role: .destructive) {
                    if isDirty {
                        showDiscardChangesAlert = true
                    } else {
                        dismiss()
                    }
                }
            }
            
            ToolbarItem(placement: .confirmationAction) {
                Button(action: saveChanges, label: {
                    Text("Save")
                })
                .disabled(!isDirty)
            }
        }
        .navigationTitle(card.isPersisted ? "Edit Card" : "New Card")
        .onDisappear() {
            modelContext.rollback()
        }
        .alert("Discard changes?", isPresented: $showDiscardChangesAlert) {
            Button("Discard", role: .destructive) {
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    private func saveChanges() {
        presentingErrors {
            if !card.isPersisted {
                modelContext.insert(card)
                deck.cards += [card]
            }
            try modelContext.save()
            dismiss()
        }
    }
}


extension Optional<String> {
    var nilOrEmpty: Bool {
        switch self {
        case .none: return true
        case .some(let string): return string.isEmpty
        }
    }
}
