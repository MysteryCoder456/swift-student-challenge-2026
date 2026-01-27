//
//  DocumentDetailView.swift
//  Swift Challenge 2026
//
//  Created by Rehatbir Singh on 1/25/26.
//

import SwiftData
import SwiftUI

struct DocumentDetailView: View {
    @Environment(\.modelContext) private var context
    @State private var document: Document?

    let documentId: Document.ID

    private func fetchDocument() async {
        var query = FetchDescriptor<Document>(predicate: #Predicate { $0.id == documentId })
        query.fetchLimit = 1

        let results = try? context.fetch(query)
        document = results?.first
    }

    var body: some View {
        Group {
            if let document {
//                Text("Viewing \(document.name)")
                List(document.writingSuggestions, id: \.self) { sugg in
                    Text(sugg)
                }
            } else {
                ProgressView()
            }
        }
        .onChange(of: documentId, initial: true) {
            Task { await fetchDocument() }
        }
    }
}

#Preview {
    @Previewable @Environment(\.modelContext) var context

    let doc = Document(
        name: "Cover Letter 1",
        jobListingContent: "",
        jobListingSkills: [],
        resumeContent: "",
        writingSuggestions: []
    )
    context.insert(doc)
    try? context.save()

    return DocumentDetailView(documentId: doc.id)
}
