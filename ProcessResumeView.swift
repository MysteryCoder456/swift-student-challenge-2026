//
//  ProcessResumeView.swift
//  Swift Challenge 2026
//
//  Created by Rehatbir Singh on 1/24/26.
//

import FoundationModels
import SwiftUI

@Generable
struct WritingSuggestionResponse {
    @Guide(description: "Suggest the best way for the user to address the particular skill in relation to their past experience. Explain how it connects to the skill. The suggestion must be brief and focused, and must NOT exceed 40 words.")
    let suggestion: String
}

struct ProcessResumeView: View {
    private static let modelInstructions = """
    You are an expert career advisor who has access to the user's résumé. You will be given a job skill and you must write a suggestion for how the user can address that skill in relation to their past experience for a cover letter.

    Here's the ussr's résumé:
    %@
    """

    @EnvironmentObject private var creationEnvironment: CreationEnvironment
    @State private var isShowingAlert = false

    let resumeContent: String

    private func generateWritingSuggestion(for skill: String, session: LanguageModelSession) async throws -> String {
        let response = try await session.respond(
            to: skill,
            generating: WritingSuggestionResponse.self,
            options: .init(temperature: 0.3)
        )
        return response.content.suggestion
    }

    private func viewTask() async {
        try? await Task.sleep(for: .seconds(1))
        creationEnvironment.resumeContent = resumeContent

        switch SystemLanguageModel.default.availability {
        case .available:
            print("LM available")
        case let .unavailable(cause):
            print("LM unavailable: \(cause)")
        }

        let prompt = String(
            format: Self.modelInstructions,
            creationEnvironment.resumeContent
        )
        let session = LanguageModelSession(instructions: prompt)

        var suggestions: [String] = []
        for skill in creationEnvironment.jobListingSkills {
            let sugg = try? await generateWritingSuggestion(for: skill, session: session)
            suggestions.append(sugg ?? "N/A")
        }
        creationEnvironment.writingSuggestions = suggestions

        creationEnvironment.navPath.removeLast(1)
        creationEnvironment.navPath.append(.finalReview)
    }

    var body: some View {
        VStack {
            ProgressView()
            Text("Processing...")
        }
        .interactiveDismissDisabled()
        .navigationBarBackButtonHidden()
        .task(viewTask)
    }
}

#Preview {
    NavigationStack {
        ProcessResumeView(resumeContent: "my resume")
    }
}
