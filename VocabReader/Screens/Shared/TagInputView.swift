////
////  Copyright © Uber Technologies, Inc. All rights reserved.
////
//
//
//import Foundation
//import SwiftUI
//import SwiftData
//
//struct TagInputView: View {
////    @Environment(\.modelContext) private var modelContext
//
//    @Binding var selectedTags: [FlashcardTag]
//    @State private var text: String = ""
//
//    @Query private var allTags: [FlashcardTag] // Provided from outside or fetched via @Query
//    
//    @State private var allTagsDict: Dictionary<String, FlashcardTag> = [:]
//
//    var filteredSuggestions: [FlashcardTag] {
//        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
//        guard !trimmed.isEmpty else { return [] }
//
//        return allTags.filter {
//            $0.name.localizedCaseInsensitiveContains(trimmed) &&
//            !selectedTags.contains(where: { $0.name.caseInsensitiveCompare($0.name) == .orderedSame })
//        }
//    }
//
//    var body: some View {
//        VStack(alignment: .leading, spacing: 8) {
//            // Display selected tags
//            ForEach(selectedTags) { tag in
//                HStack(spacing: 4) {
//                    Text(tag.name)
//                    Button {
//                        removeTag(tag)
//                    } label: {
//                        Image(systemName: "xmark.circle.fill")
//                            .font(.caption)
//                            .foregroundColor(.gray)
//                    }
//                }
//                .padding(.horizontal, 10)
//                .padding(.vertical, 6)
//                .background(Color.blue.opacity(0.2))
//                .cornerRadius(8)
//            }
//
//            // Text field input
//            TextField("Enter tags...", text: $text)
//                .textFieldStyle(.roundedBorder)
//                .onChange(of: text) { (oldValue, newValue) in
//                if oldValue != newValue, !newValue.isEmpty {
//                    handleInput(newValue)
//                }
//            }
//
//            // Suggestion dropdown
//            if !filteredSuggestions.isEmpty {
//                VStack(alignment: .leading, spacing: 0) {
//                    ForEach(filteredSuggestions, id: \.self) { suggestion in
//                        Button {
//                            selectTag(suggestion)
//                        } label: {
//                            Text(suggestion.name)
//                                .padding()
//                                .frame(maxWidth: .infinity, alignment: .leading)
//                        }
//                        .background(Color(.systemGray6))
//                    }
//                }
//                .background(Color(.systemGray5))
//                .cornerRadius(8)
//                .padding(.top, 4)
//            }
//        }
//        .padding()
//        .onChange(of: allTags) { (_, newTags) in
//            allTagsDict = createTagsDict(from: newTags)
//
//           }
//           .onAppear {
//               allTagsDict = createTagsDict(from: allTags)
//               print("selected: \(selectedTags)")
//           }
//           .onChange(of: selectedTags) { (old, new ) in
//           print("old: \(old)")
//               print("new: \(old)")
//
//           }
//    }
//
//    func createTagsDict(from newTags: [FlashcardTag]) -> Dictionary<String, FlashcardTag>  {
//        Dictionary(
//            newTags.map { ($0.name, $0) },
//            uniquingKeysWith: { (_, new) in new }
//        )
//    }
//
//    private func handleInput(_ input: String) {
//        var newValue = input
//        while let commaIndex = newValue.firstIndex(of: ",") {
//            let tagName = newValue[..<commaIndex].trimmingCharacters(in: .whitespacesAndNewlines)
//            if !tagName.isEmpty {
//                commitTag(named: tagName)
//            }
//            newValue = String(newValue[newValue.index(after: commaIndex)...])
//        }
//        text = newValue
//    }
//
//  private func commitTag(named name: String) {
//        if let existing = allTagsDict[name] {
//            selectTag(existing)
//        } else {
//            let newTag = FlashcardTag(name: name)
//            selectedTags.append(newTag)
//        }
//    }
//
//    private func selectTag(_ tag: FlashcardTag) {
//        guard !selectedTags.contains(where: { $0.name.caseInsensitiveCompare(tag.name) == .orderedSame }) else { return }
//        selectedTags.append(tag)
//        text = ""
//    }
//
//    private func removeTag(_ tag: FlashcardTag) {
//        selectedTags.removeAll { $0.id == tag.id }
//    }
//}
