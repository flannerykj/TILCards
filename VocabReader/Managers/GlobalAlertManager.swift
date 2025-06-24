//
//  File.swift
//  VocabApp
//
//  Created by Flannery Jefferson on 1/27/25.
//

import SwiftUI

struct GlobalMessage {
    var title: String
    var message: String
    var onDismiss: () -> Void
}

@Observable
class GlobalAlertManager {
    var currentMessage: GlobalMessage? {
        dismissableMessage
    }
    
    func error(_ string: String, onDismiss: @escaping () -> Void = {}) {
        dismissableMessage = .init(title: "Error", message: string, onDismiss: onDismiss)
    }
    
    func dismiss() {
        dismissableMessage?.onDismiss()
        dismissableMessage = nil
    }
    
    // MARK: Private
    
    private var dismissableMessage: GlobalMessage?
}


public struct AlertHandling: ViewModifier {
    
    @Environment(GlobalAlertManager.self) var alertManager

    var title: String {
        alertManager.currentMessage?.title ?? ""
    }
    
    var message: String {
        alertManager.currentMessage?.message ?? ""
    }
    
    var isPresented: Binding<Bool> {
        .init(get: {
            alertManager.currentMessage != nil
        }, set: {
            if !$0 {
                alertManager.dismiss()
            }
        })
    }
    
    public func body(content: Content) -> some View {
        return content
            .alert(title, isPresented: isPresented, actions: {
                Button("OK", role: .cancel) {
                    alertManager.dismiss()
                }
            }, message: {
                Text(message)
            })
    }
}
