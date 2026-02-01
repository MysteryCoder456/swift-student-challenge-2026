import SwiftData
import SwiftUI
import TipKit

@main
struct MyApp: App {
    private let modelContainer: ModelContainer

    init() {
        let isRunningInPreviews = ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"

        let config = ModelConfiguration(isStoredInMemoryOnly: isRunningInPreviews)
        let container = try! ModelContainer(
            for: Document.self,
            configurations: config
        )

        // Insert preview data
        if isRunningInPreviews {
            let doc1 = Document(
                name: "Cover Letter 1",
                jobListingContent: "Job Listing",
                jobListingSkills: ["Being good at job", "Being job at good"],
                resumeContent: "John Doe's Resume",
                writingSuggestions: ["Talk about your success at being good"]
            )
            doc1.createdOn = doc1.createdOn.addingTimeInterval(-5000)
            container.mainContext.insert(doc1)

            let doc2 = Document(
                name: "Cover Letter 2",
                jobListingContent: "Another Job Listing",
                jobListingSkills: ["Do not have skill issues", "Being smart"],
                resumeContent: "John Doe's Resume",
                writingSuggestions: ["Talk about your success at being smart", "Got stellar grades in Calculus 1, 2 and 3, and in linear algebra and matrix class."]
            )
            container.mainContext.insert(doc2)
        }

        modelContainer = container
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(modelContainer)
                .task {
                    do {
                        #if DEBUG
                            try Tips.resetDatastore()
                        #endif

                        try Tips.configure()
                    } catch {
                        print("Failed to initialize TipKit: \(error.localizedDescription)")
                    }
                }
        }
    }
}
