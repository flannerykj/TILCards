
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftUI
import AVFoundation
import Speech

struct DeckDetailView: View, ErrorPresenting {
    
    @Bindable var deck: LocalDeck
    
    @Environment(NavigationManager.self) private var navigationManager
    @Environment(GlobalAlertManager.self) var globalAlertManager
    @Environment(\.modelContext) private var modelContext
    @State var player: AVPlayer?
    
    // Editing properties
    @State private var showEditingModal = false
    @State private var showAddCardModal = false
    @State private var showDeleteConfirm = false
    @State private var isUpdating: Bool = false
    
    var body: some View {
        VStack(spacing: 0) {
            List {
                if let lastSynced = deck.syncInfo?.lastSyncedAt {
                    Text("Last synced at: \(lastSynced.formatted())")
                        .font(.footnote)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
                Section {
                    NavigationLinkButton(label: "Cards (\(deck.cards.count))") {
                        navigationManager.navigate(to: .deckDetailCards(deck))
                    }
                }
                
                Section("Stats") {
                    ReviewDashboardView(cards: deck.cards)
                }
                
                Section("Review Configuration") {
                    DeckConfigurationsView(deck: deck)
                }
            }
            
            HStack {
                Button(action: {
                    Logger.debug()
                    let cards = (deck.reviewConfigs ?? .defaults).buildReviewQueue(from: deck.cards)
                    navigationManager.navigate(to: .reviewCards(cards, deck.reviewConfigs ?? .defaults))
                }) {
                    Text("Start Review")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .cornerRadius(10)
                }
            }
            .frame(maxWidth: .infinity)
            .padding([.leading, .trailing, .top])
            .background(Material.bar)
        }
        .toolbar {
            PlatformToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: editDeck) {
                        Label("Edit deck", systemImage: "square.and.pencil")
                    }
                    
                    if let syncInfo = deck.syncInfo, let url = URL(string: syncInfo.syncURLString) {
                        Button(action: updateSyncedDeck) {
                            Label("Refresh", systemImage: "arrow.trianglehead.2.clockwise.rotate.90")
                        }
                        Button(action: {
                            openURL(url)
                        }) {
                            Label("Open Source", systemImage: "link")
                        }
                    } else {
                        Button(action: addCard) {
                            Label("Add card", systemImage: "plus")
                        }
                    }
                    Button(role: .destructive, action: deleteDeck) {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showEditingModal) {
            EditDeckScreen(deck: deck)
        }
        .alert("Delete Deck?", isPresented: $showDeleteConfirm) {
            Button("Delete", role: .destructive) {
                modelContext.delete(deck)
                presentingErrors {
                    try modelContext.save()
                    navigationManager.pop()
                }
                showDeleteConfirm = false
            }
            Button("Cancel", role: .cancel) {}
        }
        .navigationTitle(deck.name)
    }
    
    func openURL(_ url: URL) {
        #if os(iOS)
        UIApplication.shared.open(url)
        #else
        NSWorkspace.shared.open(url)
        #endif
    }
    
    func editDeck() {
        showEditingModal = true
    }
    
    func deleteDeck() {
        showDeleteConfirm = true
    }
    
    func addCard() {
        let newCard = Flashcard(frontFace: .init(token: ""),
                                backFace: .init(token: ""),
                                deck: deck,
                                reviews: [],
        tags: [])
        
        navigationManager.navigate(to: .editableCardDetail(newCard, deck))
    }
    
    func updateSyncedDeck() {
        isUpdating = true
        Task {
            do {
                guard let syncInfo = deck.syncInfo,
                      let template = CSVToCardTemplate(rawValue: syncInfo.templateID),
                      let url = URL(string: syncInfo.syncURLString) else {
                    throw ErrorMessage("Missing sync info for deck \(deck.name)")
                }
                
                var existingByUUID = Dictionary(uniqueKeysWithValues: deck.cards.map { ($0.uuid, $0) })
                let content = try await syncInfo.fetchContent()
                let newCards = try await template.buildCards(from: content, for: deck)
                for newCard in newCards {
                    if let existing = existingByUUID[newCard.uuid] {
                        existing.copyContentsOf(newCard)
                    } else {
                        existingByUUID[newCard.uuid] = newCard
                    }
                }
                deck.cards = Array(existingByUUID.values)
                deck.syncInfo?.lastSyncedAt = .init()
                try modelContext.save()
                isUpdating = false
            } catch {
                isUpdating = false
            }
        }
    }
}

extension NumberFormatter {
    static var integer: NumberFormatter {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter
    }
}

enum PlatformToolbarPlacement {
    case primary
    case secondary
    case bottomBar
    case navigationBarLeading
    case navigationBarTrailing
    case automatic
}

struct PlatformToolbarItem<Content: View>: ToolbarContent {
    var placement: PlatformToolbarPlacement
    @ViewBuilder var content: () -> Content

    var body: some ToolbarContent {
        Group {
            #if os(iOS)
            switch placement {
            case .primary:
                ToolbarItem(placement: .primaryAction) {
                    content()
                }
            case .secondary:
                ToolbarItem(placement: .secondaryAction) {
                    content()
                }
            case .bottomBar:
                ToolbarItem(placement: .bottomBar) {
                    content()
                }
            case .navigationBarLeading:
                ToolbarItem(placement: .navigationBarLeading) {
                    content()
                }
            case .navigationBarTrailing:
                ToolbarItem(placement: .navigationBarTrailing) {
                    content()
                }
            case .automatic:
                ToolbarItem {
                    content()
                }
            }
            #elseif os(macOS)
            switch placement {
            case .primary, .navigationBarTrailing:
                ToolbarItem(placement: .automatic) {
                    content()
                }
            case .secondary, .navigationBarLeading:
                ToolbarItem(placement: .principal) {
                    content()
                }
            case .bottomBar:
                // macOS does not have bottom bar toolbar item; default to automatic
                ToolbarItem(placement: .automatic) {
                    content()
                }
            case .automatic:
                ToolbarItem {
                    content()
                }
            }
            #endif
        }
    }
}
