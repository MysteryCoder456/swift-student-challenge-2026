//
//  ContentView.swift
//  ClearLetter
//
//  Created by Rehatbir Singh on 3/30/26.
//

import SwiftData
import SwiftUI
import Combine

class CreationEnvironment: ObservableObject {
    @AppStorage("showing.welcome") var isShowingWelcome: Bool = false
    @Published var navPath: [CreationDestination] = []

    @Published var newDocName = ""
    @Published var jobListingContent = ""
    @Published var jobListingRequirements: [Requirement] = []
    @Published var resumeContent = ""
    @Published var writingSuggestions: [String] = []
}

@MainActor
enum CreationDestination: Hashable {
    case jobListing
    case processJobListing(listingContent: String)
    case reviewJobSkills(jobSkills: [Requirement])
    case resume
    case processResume(resumeContent: String)
    case finalReview

    @ViewBuilder
    var computedDestination: some View {
        switch self {
        case .jobListing:
            JobListingView()
        case let .processJobListing(listingContent):
            ProcessListingView(jobListingContent: listingContent)
        case let .reviewJobSkills(jobSkills):
            ReviewSkillsView(skills: jobSkills)
        case .resume:
            ResumeView()
        case let .processResume(resumeContent: resumeContent):
            ProcessResumeView(resumeContent: resumeContent)
        case .finalReview:
            FinalReviewView()
        }
    }
}

struct ContentView: View {
    @Environment(\.modelContext) private var context

    @StateObject private var creationEnvironment = CreationEnvironment()

    @Query(sort: \Document.createdOn, order: .reverse) private var documents: [Document]
    @State private var selectedDocumentId: Document.ID?
    @State private var searchText: String = ""

    private var filteredDocuments: [Document] {
        let trimmedSearchText = searchText.trimmingCharacters(in: .whitespaces).lowercased()
        guard !trimmedSearchText.isEmpty else { return documents }

        return documents.filter { doc in
            let draftedContent = String(doc.draftedContent.characters)
            return doc.name.lowercased().contains(trimmedSearchText) || draftedContent.lowercased().contains(trimmedSearchText)
        }
    }

    var body: some View {
        NavigationSplitView {
            Group {
                if documents.isEmpty {
                    ContentUnavailableView("No Documents Found", systemImage: "document.fill")
                        .foregroundStyle(.secondary)
                } else {
                    List(filteredDocuments, selection: $selectedDocumentId) { doc in
                        VStack(alignment: .leading) {
                            Text(doc.name)
                            Text(doc.createdOn.formatted())
                                .foregroundStyle(.secondary)
                        }
                        .swipeActions(allowsFullSwipe: false) {
                            Button("Delete", role: .destructive) {
                                context.delete(doc)
                                try? context.save()
                            }
                        }
                    }
                    .searchable(text: $searchText, prompt: "Search Letters")
                }
            }
            .toolbar {
                Button("Create Document", systemImage: "plus") {
                    creationEnvironment.isShowingWelcome = true
                }
            }
        } detail: {
            if let selectedDocumentId {
                DocumentDetailView(documentId: selectedDocumentId)
            } else {
                ContentUnavailableView("No Document Selected", systemImage: "pencil.line")
                    .foregroundStyle(.secondary)
            }
        }
        .sheet(isPresented: $creationEnvironment.isShowingWelcome) {
            NavigationStack(path: $creationEnvironment.navPath) {
                VStack {
                    Text("Welcome to\nClearLetter")
                        .font(.title)
                        .multilineTextAlignment(.center)

                    Text("Make sure to have your resume\ndownloaded as a PDF.")
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.bottom)

                    VStack {
                        NavigationLink(
                            "Get Started",
                            value: CreationDestination.jobListing
                        )
                        .buttonStyle(.glassProminent)

                        Button("Browse") {
                            creationEnvironment.isShowingWelcome = false
                        }
                    }
                }
                .navigationDestination(for: CreationDestination.self) { value in
                    value.computedDestination
                }
            }
            .presentationDetents([.large])
            .environmentObject(creationEnvironment)
        }
    }
}
