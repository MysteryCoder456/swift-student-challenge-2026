//
//  DocumentDetailView.swift
//  Swift Challenge 2026
//
//  Created by Rehatbir Singh on 1/25/26.
//

import SwiftData
import SwiftUI

struct SuggestionTableData: Identifiable {
    let skill: String
    let suggestion: String

    let id = UUID()
}

struct DocumentDetailView: View {
    @Environment(\.modelContext) private var context
    @State private var document: Document?

    let documentId: Document.ID

    private var tableRows: [SuggestionTableData]? {
        guard let document else { return nil }

        return zip(document.jobListingSkills, document.writingSuggestions)
            .map { SuggestionTableData(skill: $0, suggestion: $1) }
    }

    private func fetchDocument() async {
        var query = FetchDescriptor<Document>(predicate: #Predicate { $0.id == documentId })
        query.fetchLimit = 1

        let results = try? context.fetch(query)
        document = results?.first
    }

    var body: some View {
        Group {
            if let tableRows {
                Table(of: SuggestionTableData.self) {
                    TableColumn("Skill") { data in
                        Text(data.skill)
                            .lineLimit(5)
                    }
                    TableColumn("Writing Suggestion") { data in
                        Text(data.suggestion)
                            .lineLimit(5)
                    }
                } rows: {
                    ForEach(tableRows) { data in
                        TableRow(data)
                    }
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
