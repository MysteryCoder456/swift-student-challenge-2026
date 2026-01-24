import SwiftUI

class CreationEnvironment: ObservableObject {
    @Published var navPath: [CreationDestination] = []

    @Published var newDocName = ""
    @Published var jobListingContent = ""
    @Published var jobListingSkills: [String] = []
    @Published var resumeContent = ""
}

@MainActor
enum CreationDestination: Hashable {
    case jobListing
    case processJobListing(listingContent: String)
    case reviewJobSkills(jobSkills: [String])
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
    @StateObject private var creationEnvironment = CreationEnvironment()
    @State private var isShowingWelcome = true

    var body: some View {
        NavigationSplitView {} detail: {}
            .sheet(isPresented: $isShowingWelcome) {
                NavigationStack(path: $creationEnvironment.navPath) {
                    VStack {
                        Text("Welcome to\nCover Letter Helper")
                            .font(.title)
                            .multilineTextAlignment(.center)

                        VStack {
                            NavigationLink(
                                "Get Started",
                                value: CreationDestination.jobListing
                            )
                            .buttonStyle(.glassProminent)

                            Button("Browse") {
                                isShowingWelcome = false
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
