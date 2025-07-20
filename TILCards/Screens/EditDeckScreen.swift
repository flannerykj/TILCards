
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftUI
import SwiftData

struct EditDeckScreen: View, ErrorPresenting {
    @Bindable var deck: LocalDeck
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(GlobalAlertManager.self) var globalAlertManager: GlobalAlertManager

    @State var showDiscardChangesAlert: Bool = false
    
    var isDirty: Bool {
        modelContext.changedModelsArray.contains(where: { $0.id == deck.id })
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Deck name", text: $deck.name)
                }
            }
            .navigationTitle("Edit Deck")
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
        }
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
            try modelContext.save()
            dismiss()
        }
    }
}



