//
//  DocumentDetailView.swift
//  Swift Challenge 2026
//
//  Created by Rehatbir Singh on 1/25/26.
//

import SwiftData
import SwiftUI
import TipKit

struct SuggestionTableTip: Tip {
    var title: Text {
        Text("Writing Suggestions")
    }

    var message: Text? {
        Text("View personalized writing points tailored to your résumé")
    }

    var image: Image? {
        Image(systemName: "text.quote")
    }
}

struct DocumentTitleTip: Tip {
    var title: Text {
        Text("Document Title")
    }

    var message: Text? {
        Text("Edit the document's title to better reflect its purpose")
    }

    var image: Image? {
        Image(systemName: "rectangle.and.pencil.and.ellipsis")
    }
}

struct DraftContentTip: Tip {
    var title: Text {
        Text("Begin Writing")
    }

    var message: Text? {
        Text("Start drafting your cover letter here")
    }

    var image: Image? {
        Image(systemName: "pencil.and.scribble")
    }
}

struct SuggestionTableData: Identifiable {
    let skill: Requirement
    let suggestion: String

    let id = UUID()
}

struct DocumentDetailView: View {
    @Environment(\.modelContext) private var context

    @State private var document: Document?
    @State private var isShowingSuggestions = false
    @State private var tipGroup = TipGroup(.ordered) {
        SuggestionTableTip()
        DocumentTitleTip()
        DraftContentTip()
    }

    let documentId: Document.ID

    private var tableRows: [SuggestionTableData]? {
        guard let document else { return nil }

        return zip(
            document.jobListingRequirements,
            document.writingSuggestions
        )
            .map { SuggestionTableData(skill: $0, suggestion: $1) }
    }

    private var documentName: Binding<String>? {
        guard let document else { return nil }
        return Binding {
            document.name
        } set: {
            document.name = $0
        }
    }

    private var draftedContent: Binding<AttributedString>? {
        guard let document else { return nil }
        return Binding {
            document.draftedContent
        } set: {
            document.draftedContent = $0
        }
    }

    private func fetchDocument() async {
        var query = FetchDescriptor<Document>(predicate: #Predicate { $0.id == documentId })
        query.fetchLimit = 1

        let results = try? context.fetch(query)
        document = results?.first
    }

    var body: some View {
        VStack(alignment: .leading) {
            if let documentName {
                TextField("Document Title", text: documentName)
                    .font(.largeTitle)
                    .bold()
                    .popoverTip(
                        tipGroup.currentTip as? DocumentTitleTip,
                        arrowEdge: .top
                    )
            }

            if let draftedContent {
                TextEditor(text: draftedContent)
                    .padding(.horizontal, -4)
                    .popoverTip(
                        tipGroup.currentTip as? DraftContentTip,
                        arrowEdge: .bottom
                    )
            }
        }
        .padding(.horizontal)
        .padding(.top)
        .toolbar {
            Button("Show Suggestion Table", systemImage: "info") {
                isShowingSuggestions = true

                if let tip = tipGroup.currentTip as? SuggestionTableTip {
                    tip.invalidate(reason: .actionPerformed)
                }
            }
            .buttonStyle(.plain)
            .popoverTip(
                tipGroup.currentTip as? SuggestionTableTip,
                arrowEdge: .top
            )
        }
        .sheet(isPresented: $isShowingSuggestions) {
            if let tableRows {
                Table(of: SuggestionTableData.self) {
                    TableColumn("Skill") { data in
                        Text(data.skill.description)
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
                .padding(.top, 2)
                .frame(minWidth: 600, minHeight: 600)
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
        jobListingRequirements: [],
        resumeContent: "",
        writingSuggestions: []
    )
    context.insert(doc)
    try? context.save()

    return DocumentDetailView(documentId: doc.id)
}
