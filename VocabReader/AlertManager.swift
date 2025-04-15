//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftUI


struct AppAlert {
    let type: AlertType
    let message: String
    
    enum AlertType {
        case error
    }
}

@Observable class AlertsManager {
    private(set) var stack: [AppAlert] = []
    
    func showError(_ message: String) {
        stack.append(AppAlert(type: .error, message: message))
    }
    
    var activeAlert: AppAlert? {
        stack.last
    }
    
    func dismissCurrent() {
        _ = stack.removeLast()
    }
}

struct PresentingAlerts: ViewModifier {
    @State var manager: AlertsManager
    
    var isErrorPresented: Binding<Bool> {
        Binding<Bool>(get: { return manager.activeAlert != nil },
                      set: { if !$0 {
                          manager.dismissCurrent()
                      }})
    }
    
    func body(content: Content) -> some View {
        return content
            .confirmationDialog("Error: \(manager.activeAlert!.message)",
                                isPresented: isErrorPresented, actions: {})
    }
}

struct AlertsManagerEnvironmentKey: EnvironmentKey {

    typealias Value = AlertsManager

    static let defaultValue: Value = .init()

}

extension EnvironmentValues {
    var alertsManager: AlertsManager {
        get { self[AlertsManagerEnvironmentKey.self] }
        set { self[AlertsManagerEnvironmentKey.self] = newValue }
    }
}
