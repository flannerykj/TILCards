//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftUI
import SwiftData

struct CardDetailView: View {
    let deck: LocalDeck
    @Bindable var card: Flashcard
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    // Local scratch copies of form input for editing
    @State private var frontToken: String = ""
    @State private var backToken: String = ""
    @State private var frontLang: String = ""
    @State private var backLang: String = ""

    @State private var isDirty: Bool = false

    var body: some View {
        Form {
            Section(header: Text("Front Face")) {
                TextField("Token", text: $frontToken.onChange { isDirty = true })
                TextField("Language", text: $frontLang.onChange { isDirty = true })
            }

            Section(header: Text("Back Face")) {
                TextField("Token", text: $backToken.onChange { isDirty = true })
                TextField("Language", text: $backLang.onChange { isDirty = true })
            }

            if isDirty {
                Section {
                    Button(card.isPersisted ? "Save Changes" : "Save") {
                        saveChanges()
                        dismiss()
                    }
                    .disabled(!isDirty)
                }
            }
        }
        .navigationTitle(card.isPersisted ? "Edit Card" : "New Card")
        .onAppear(perform: loadInitialValues)
    }

    private func loadInitialValues() {
        frontToken = card.frontFace?.token ?? ""
        frontLang = card.frontFace?.language ?? ""
        backToken = card.backFace?.token ?? ""
        backLang = card.backFace?.language ?? ""
    }

    private func saveChanges() {
        if card.frontFace == nil {
            card.frontFace = Cardface(token: frontToken, language: frontLang)
        } else {
            card.frontFace?.token = frontToken
            card.frontFace?.language = frontLang
        }

        if card.backFace == nil {
            card.backFace = Cardface(token: backToken, language: backLang)
        } else {
            card.backFace?.token = backToken
            card.backFace?.language = backLang
        }
        card.deck = deck
        modelContext.insert(card)
        try! modelContext.save()
        isDirty = false
    }
}

extension Binding where Value: Equatable  {
    func onChange(_ handler: @escaping () -> Void) -> Binding<Value> {
        Binding(
            get: { self.wrappedValue },
            set: { newValue in
                if newValue != wrappedValue {
                    self.wrappedValue = newValue
                    handler()
                }
            }
        )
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
