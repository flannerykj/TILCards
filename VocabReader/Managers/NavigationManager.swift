import SwiftUI

enum NavigationDestination: Equatable, Hashable {
    case deckDetail(LocalDeck)
    case reviewDeck(LocalDeck)
    case deckDetailCards(LocalDeck)
    case editableCardDetail(Flashcard, LocalDeck)
}

@Observable
class NavigationManager {
    var path: NavigationPath = NavigationPath()
    
    func navigate(to destination: NavigationDestination) {
        path.append(destination)
    }
    
    func pop() {
        if !path.isEmpty {
            path.removeLast()
        }
    }
    
    func popToRoot() {
        path.removeLast(path.count)
    }
} 
