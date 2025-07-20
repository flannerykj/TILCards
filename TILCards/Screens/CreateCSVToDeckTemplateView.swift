////
////  Copyright © Uber Technologies, Inc. All rights reserved.
////
//
//
//import Foundation
//import SwiftUI
//import SwiftData
//
//struct CSVTemplateSelectionView: View {
//    @Environment(\.modelContext) private var context
//    
//    @Binding var selectedTemplate: CSVColumnToCardFieldsTemplate
//    let allTemplates: [CSVColumnToCardFieldsTemplate]
//    @Binding var saveTemplate: Bool
//
//    
//    @Binding
//    var newTemplate: CSVColumnToCardFieldsTemplate
//    
//    let maxColumnIndex = 50
//    
//    var body: some View {
//        Group {
//            Section(header: Text("CSV Columns Mapping")) {
//                
//                Picker("Select a Template", selection: $selectedTemplate) {
//                    ForEach(CSVToCardTemplate.allCases) { template in
//                        Text(template.rawValue)
//                            .tag(template.rawValue)
//                    }
//                }
//                .pickerStyle(.menu)
//                
//                if selectedTemplate == newTemplate {
////                    Toggle("Save this template", isOn: $saveTemplate)
////                    if saveTemplate {
////                        TextFormField(label: "Template Name", text: Binding(
////                            get: { selectedTemplate.templateName ?? "" },
////                            set: { selectedTemplate.templateName = $0 }
////                        ))
////                    }
//                    
//                    Stepper("Ignore First Rows: \(selectedTemplate.ignoreFirstRows)", value: $selectedTemplate.ignoreFirstRows, in: 0...10)
//                    
//                    TextFormField(label: "Card uuid", text: .init(get: {
//                        if let colIndex = selectedTemplate.uuidColumnMapping { return String(colIndex) }
//                        return ""
//                    }, set: {
//                        if let colIndex = Int($0) {
//                            selectedTemplate.uuidColumnMapping = colIndex
//                        } else {
//                            selectedTemplate.uuidColumnMapping = nil
//                        }
//                    }))
//
//                    CardfaceFormFields(cardFace: .front, template: $selectedTemplate)
//                    CardfaceFormFields(cardFace: .back, template: $selectedTemplate)
//                }
//            }
//        }
//    }
//}
//
//
//
//struct CardfaceFormFields: View {
//    let cardFace: Face
//    @Binding var template: CSVColumnToCardFieldsTemplate
//    let maxColumnIndex = 50
//    
//    func bindingForField(_ field: CardfaceField) -> Binding<Int> {
//        Binding(
//            get: { template[cardFace, field] ?? -1 },
//            set: { newValue in
//                if newValue >= 0 {
//                    template[cardFace, field] = newValue
//                } else {
//                    template[cardFace, field] = -1
//                }
//            }
//        )
//    }
//    
//    var body: some View {
//        ForEach(CardfaceField.allCases, id: \.self) { field in
//            HStack {
//                Picker("\(cardFace.label): \(field.label)", selection: bindingForField(field)) {
//                    Text("—").tag(-1)
//                    ForEach(0..<maxColumnIndex, id: \.self) { index in
//                        Text("\(index)").tag(index)
//                    }
//                }
//                .pickerStyle(MenuPickerStyle())
//            }
//        }
//    }
//}
