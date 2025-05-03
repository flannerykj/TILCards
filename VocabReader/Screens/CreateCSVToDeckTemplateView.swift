//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftUI
import SwiftData

struct CreateCSVToDeckTemplateView: View {
    @Environment(\.modelContext) private var context
    
    @Binding var template: CSVColumnToCardFieldsTemplate
    
    @Binding var saveTemplate: Bool
    
    let maxColumnIndex = 50
    
    var body: some View {
        Form {
            Section(header: Text("Template Info")) {
                Toggle("Save this template", isOn: $saveTemplate)
                if saveTemplate {
                    TextField("Template Name", text: Binding(
                        get: { template.templateName ?? "" },
                        set: { template.templateName = $0 }
                    ))
                }
                
                Stepper("Ignore First Rows: \(template.ignoreFirstRows)", value: $template.ignoreFirstRows, in: 0...10)
            }

            Section(header: Text("Front Face Mapping")) {
                ForEach(CardfaceField.allCases, id: \.self) { field in
                    HStack {
                        Text(field.rawValue)
                        Spacer()
                        Picker("Column", selection: Binding(
                            get: { template[.front, field] ?? -1 },
                            set: { newValue in
                                if newValue >= 0 {
                                    template[.front, field] = newValue
                                } else {
                                    template.frontFaceMappings.removeValue(forKey: field.rawValue)
                                }
                            }
                        )) {
                            Text("—").tag(-1)
                            ForEach(0..<maxColumnIndex, id: \.self) { index in
                                Text("\(index)").tag(index)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                    }
                }
            }
            
            Section(header: Text("Back Face Mapping")) {
                ForEach(CardfaceField.allCases, id: \.self) { field in
                    HStack {
                        Text(field.rawValue)
                        Spacer()
                        Picker("Column", selection: Binding(
                            get: { template[.back, field] ?? -1 },
                            set: { newValue in
                                if newValue >= 0 {
                                    template[.back, field] = newValue
                                } else {
                                    template.backFaceMappings.removeValue(forKey: field.rawValue)
                                }
                            }
                        )) {
                            Text("—").tag(-1)
                            ForEach(0..<maxColumnIndex, id: \.self) { index in
                                Text("\(index)").tag(index)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                    }
                }
            }
        }
    }
}

