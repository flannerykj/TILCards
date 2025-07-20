
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftUI


extension Binding {
    func map<Transformed>(transform: @escaping (Value) -> Transformed) -> Binding<Transformed> {
        .init {
            transform(wrappedValue)
        } set: { newValue in
            guard let newValue = newValue as? Value else { return }
            self.wrappedValue = newValue
        }
    }
    
    func notNil<T>() -> Binding<Bool> where Value == T? {
        .init(
            get: { wrappedValue != nil },
            set: { newValue in
                if !newValue {
                    wrappedValue = nil
                }
            }
        )
    }
}

extension Binding where Value == Optional<String> {
    var emptyIfNil: Binding<String> {
        .init(get: {
            self.wrappedValue ?? ""
        }, set: { 
            if !$0.isEmpty {
                self.wrappedValue = $0
            }
        })
    }
}


extension Binding where Value == Optional<Int> {
    var zeroIfNil: Binding<Int> {
        .init(get: {
            self.wrappedValue ?? 0
        }, set: {
            self.wrappedValue = $0
        })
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
