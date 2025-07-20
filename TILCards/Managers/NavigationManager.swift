import SwiftUI

enum NavigationDestination: Equatable, Hashable {
    case deckDetail(LocalDeck)
    case reviewCards([ReviewCard], DeckReviewConfiguration)
    case deckDetailCards(LocalDeck)
    case editableCardDetail(Flashcard, LocalDeck)
}

@Observable
class NavigationManager {
    
    var _path: NavigationPath = NavigationPath()
    
    private(set) var destinationPath: [NavigationDestination] = []
    
    func navigate(to destination: NavigationDestination) {
        Logger.debug()
        _path.append(destination)
        destinationPath.append(destination)
    }
    
    func pop() {
        if !_path.isEmpty {
            _path.removeLast()
            destinationPath.removeLast()
        }
    }
    
    func popToRoot() {
        _path.removeLast(_path.count)
        destinationPath.removeLast(destinationPath.count)
    }
} 
