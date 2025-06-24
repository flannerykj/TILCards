////
////  File.swift
////  VocabApp
////
////  Created by Flannery Jefferson on 1/27/25.
////
//
//import SwiftUI
//import CSV
//import SwiftData
//
//struct AddSyncedDeckView: View {
//    @State var deckName = "Dates"
//    @State var deckURLString = "https://docs.google.com/spreadsheets/d/e/2PACX-1vTslmgH8UUXowJSdAVstCCUufGYJTuqJyVGBIW6WM-8ItYLKcRS-RJpPrdS6zyN50UUdPP32kHXzWxC/pub?gid=0&single=true&output=csv"
//    @State var state: AddDeckState = .initial
//    @State var selectedTemplate: CSVColumnToCardFieldsTemplate
//    @State var saveNewTemplate: Bool = false
//    @State var newTemplate: CSVColumnToCardFieldsTemplate
//    @Query var templates: [CSVColumnToCardFieldsTemplate]
//    enum AddDeckState: Equatable {
//        case initial
//        case saving
//        case complete
//        case error(String)
//    }
//    
//    @Binding var showAddDeckModal: Bool
//    @Environment(GlobalAlertManager.self) var alertManager
//
//
//    var body: some View {
//        
//        Form {
//            VStack {
//                TextFormField(label: "Deck name", text: $deckName)
//                TextFormField(label: "URL", text: $deckURLString)
//
//                Spacer()
//                
//                Button("Save") {
//                    save()
//                }
//                
//                CSVTemplateSelectionView(selectedTemplate: $selectedTemplate,
//                                         allTemplates: templates,
//                                         saveTemplate: $saveNewTemplate,
//                                         newTemplate: $newTemplate)
//            }
//        }
//        .onChange(of: state) { (prev, next) in
//            switch (prev, next) {
//            case (.saving, .complete):
//                showAddDeckModal = false
//            case (.saving, .error(let errorMessage)):
//                alertManager.error(errorMessage) {
//                    state = .initial
//                }
//            default:
//                break
//            }
//        }
//        
//    }
//
//    func save() {
//        guard case AddDeckState.initial = state else {
//            return
//        }
//        state = .saving
//        
//        Task {
//            do {
//                let syncInfo = DeckSyncInfo(syncURLString: deckURLString,
//                                            host: .googleSheets,
//                                            template: .til)
//                
//                let cards = try await DeckBuilder.fetchCards(from: syncInfo)
//                Logger.shared.debug("did fetch cards")
//                let deck = LocalDeck(name: deckName,
//                                     createdAt: .init(),
//                                     syncInfo: syncInfo,
//                                     cards: cards,
//                                     reviewConfigs: .init(cardOrientation: .frontToBack,
//                                                          revisionMode: .fsrs))
//                
//                
//                Logger.shared.debug("will insert deck... ")
//                
//                _ = try decksViewModel.insertLocalDeck(deck: deck)
//                state = .complete
//            } catch {
//                state = .error(error.localizedDescription)
//            }
//        }
//    }
//}
