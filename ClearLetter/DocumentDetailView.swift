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
        Text("View personalized writing points tailored to your résumé.")
    }

    var image: Image? {
        Image(systemName: "text.quote")
    }
}

struct CoverageAnalysisTip: Tip {
    var title: Text {
        Text("Draft Analysis")
    }

    var message: Text? {
        Text("Check your draft for job requirement coverage. You can only use this once you start writing.")
    }

    var image: Image? {
        Image(systemName: "chart.bar.fill", variableValue: 0.5)
    }
}

struct DraftContentTip: Tip {
    var title: Text {
        Text("Begin Writing")
    }

    var message: Text? {
        Text("Start drafting your cover letter below. You can also change the document title above.")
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
    @State private var coverageAnalyzer: CoverageAnalyzer?

    @State private var isShowingSuggestions = false

    @State private var isShowingCoverageAnalysis = false
    @State private var coverageAnalysisTask: Task<Void, Never>?
    @State private var isCoverageAnalysisInProgress = false

    @State private var editorScrollOffset: CGPoint = .zero
    @State private var lineRects: [CGRect] = []

    @State private var toolbarTips = TipGroup(.ordered) {
        SuggestionTableTip()
        CoverageAnalysisTip()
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

    private var isEligibleForAnalysis: Bool {
        (document?.draftedContent.characters.count ?? 0) >= 100
    }

    @ViewBuilder
    private var editorOverlays: some View {
        if !lineRects.isEmpty, let analysis = document?.coverageAnalysis {
            let filteredAnalysis = Array(analysis.enumerated())
                .filter { _, a in
                    a.location != nil && a.location! < lineRects.count
                }
            var occupiedPositions: Set<CGPoint> = []

            VStack {
                ZStack(alignment: .topLeading) {
                    ForEach(filteredAnalysis, id: \.offset) { i, analysis in
                        let rect = lineRects[analysis.location!]

                        var position = CGPoint(x: rect.maxX + 16, y: rect.midY - editorScrollOffset.y)
                        while occupiedPositions.contains(position) {
                            position.x += 28
                        }
                        occupiedPositions.insert(position)

                        return HStack {
                            AnalysisOverlay(
                                analysis,
                                listIndex: i,
                                isShowingAnalysisSheet: $isShowingCoverageAnalysis
                            )
                            .position(position)

                            Spacer()
                        }
                    }
                }

                Spacer()
            }
        }
    }

    private func fetchDocument() {
        var query = FetchDescriptor<Document>(predicate: #Predicate { $0.id == documentId })
        query.fetchLimit = 1

        let results = try! context.fetch(query)

        if let document = results.first {
            self.document = document
            coverageAnalyzer = CoverageAnalyzer(jobRequirements: document.jobListingRequirements)
        }
    }

    private func initiateDraftAnalysis() {
        guard let coverageAnalyzer, let document else { return }

        let plainTextContent = String(document.draftedContent.characters)

        coverageAnalysisTask?.cancel()
        coverageAnalysisTask = Task {
            do {
                // Make sure user has stopped typing completely
                try await Task.sleep(for: .seconds(3))

                isCoverageAnalysisInProgress = true
                document.coverageAnalysis = []

                defer { isCoverageAnalysisInProgress = false }
                document.coverageAnalysis = try await coverageAnalyzer.analyze(draft: plainTextContent)
            } catch is CancellationError {
                // User is still typing...
            } catch {
                print(error)
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading) {
            if let documentName {
                TextField("Document Title", text: documentName)
                    .font(.largeTitle)
                    .bold()
            }

            TipView(DraftContentTip())

            if let draftedContent {
                ZStack {
//                    TextEditor(text: draftedContent)
                    ScrollTrackingTextEditor(text: draftedContent) { offset in
                        editorScrollOffset = offset
                    }
                    .padding(.horizontal, -4)
                    .onChange(of: draftedContent.wrappedValue) {
                        if isEligibleForAnalysis && !isCoverageAnalysisInProgress {
                            initiateDraftAnalysis()
                        }
                    }

                    // Ghost text for calculating layouts
                    Text(draftedContent.wrappedValue)
                        .frame(
                            maxWidth: .greatestFiniteMagnitude,
                            maxHeight: .greatestFiniteMagnitude,
                            alignment: .topLeading
                        )
                        .opacity(0)
                        .allowsHitTesting(false)
                        .textRenderer(LayoutMeasuringRenderer { rects in
                            self.lineRects = rects
                        })
                        .overlay { editorOverlays }
                        .padding(.top, 8.5)
                        .padding(.leading, 1)
                }
            }
        }
        .padding(.horizontal)
        .padding(.trailing, 64)
        .toolbar {
            Button {
                isShowingCoverageAnalysis = true

                if let tip = toolbarTips.currentTip as? CoverageAnalysisTip {
                    tip.invalidate(reason: .actionPerformed)
                }
            } label: {
                if isCoverageAnalysisInProgress {
                    ProgressView()
                } else {
                    Label("Coverage", systemImage: "chart.bar.fill")
                }
            }
            .disabled(isCoverageAnalysisInProgress)
            .popoverTip(
                toolbarTips.currentTip as? CoverageAnalysisTip,
                arrowEdge: .top
            )

            Button("Show Suggestion Table", systemImage: "info") {
                isShowingSuggestions = true

                if let tip = toolbarTips.currentTip as? SuggestionTableTip {
                    tip.invalidate(reason: .actionPerformed)
                }
            }
            .buttonStyle(.plain)
            .popoverTip(
                toolbarTips.currentTip as? SuggestionTableTip,
                arrowEdge: .top
            )
        }
        .sheet(isPresented: $isShowingSuggestions) {
            if let tableRows {
                Table(of: SuggestionTableData.self) {
                    TableColumn("Skill") { data in
                        Text(data.skill.description)
                            .lineLimit(7)
                    }
                    TableColumn("Writing Suggestion") { data in
                        Text(data.suggestion)
                            .lineLimit(7)
                    }
                } rows: {
                    ForEach(tableRows) { data in
                        TableRow(data)
                    }
                }
                .padding(.top, 2)
                .frame(minWidth: 800, minHeight: 600)
            } else {
                ProgressView()
            }
        }
        .sheet(isPresented: $isShowingCoverageAnalysis) {
            if let coverageAnalysis = document?.coverageAnalysis, !coverageAnalysis.isEmpty {
                List {
                    Section {
                        ForEach(Array(coverageAnalysis.enumerated()), id: \.offset) { i, analysis in
                            HStack(alignment: .top) {
                                analysis.coverageLevel.label
                                    .labelStyle(.iconOnly)
                                    .bold()
                                    .frame(minWidth: 16, alignment: .center)
                                    .padding(.trailing, 8)

                                Text("\(i + 1). \(analysis.justification)")
                                    .lineLimit(5)
                            }
                        }
                    } header: {
                        Text("Draft Coverage")
                            .padding(.top)
                    }
                }
            } else {
                ContentUnavailableView(
                    "No Insights Yet",
                    systemImage: "magnifyingglass",
                    description: Text("Start writing to see coverage analysis")
                )
                .foregroundStyle(.secondary)
            }
        }
        .onChange(of: documentId, initial: true) {
            fetchDocument()
        }
    }
}

#Preview {
    let container = try! ModelContainer(
        for: Document.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let context = container.mainContext

    let doc = Document(
        name: "Backend Developer",
        jobListingContent: "",
        jobListingRequirements: [
            Requirement(description: "Strong fundamentals in data structures, networking, and systems", priority: .high),
            Requirement(description: "Experience with at least one backend language, e.g., Python, Go, Java, Rust", priority: .high),
            Requirement(description: "Comfort with SQL and basic infrastructure concepts", priority: .medium),
            Requirement(description: "Experience with distributed systems or high-traffic services", priority: .low),
            Requirement(description: "Familiarity with Docker and cloud platforms", priority: .low),
        ],
        resumeContent: "",
        writingSuggestions: [
            "Demonstrated strong fundamentals in data structures, networking, and systems by developing a decentralized video calling app using Rust, Tauri, and Iroh, and a Monte Carlo path tracing renderer using C and OpenGL.",
            "Demonstrated experience with backend languages by building a React/SPFx timesheet tracker and a legal chatbot using FastAPI, React, and RAG.",
            "Demonstrated comfort with SQL and basic infrastructure concepts by building a React/ SPFx timesheet tracker integrated with SAP-integrated SharePoint and handling data modeling and SharePoint API integration.",
            "Demonstrated experience with distributed systems by building a real-time multiplayer| typing game using WebSockets and Redis-backed shared state to synchronize game lobbies across multiple Flask servers.",
            "Demonstrated familiarity with Docker and cloud platforms by containerizing the Blitz Board system using Docker and self-hosting it using Nginx.",
        ]
    )
    context.insert(doc)
    try? context.save()

    return NavigationStack {
        DocumentDetailView(documentId: doc.id)
            .modelContainer(container)
    }
}
