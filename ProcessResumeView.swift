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
    @Guide(description: "Explanation of demonstration in a 'Did X to acheive Y' format. Keep it direct and concise. Must be approximately 15-20 words long and ABSOLUTELY MUST NOT exceed more than 30 words.")
    let suggestion: String
}

struct ProcessResumeView: View {
    private static let modelInstructions = """
    You are an expert career advisor who is given a resume describing projects, coursework, experience, awards, etc. You will also be given a specific job listing requirement. Your task is to write a 1–2 sentence explanation showing how the resume demonstrates the listed requirement.

    Rules:
    - Be concrete, specific, and evidence-based.
    - Reference projects, tools, or outcomes, not generic skills.
    - Do not repeat or paraphrase the job listing wording.
    - Do not invent experience that is not present in the resume.
    - Prefer actions and results over descriptions.
    - If the resume only weakly supports the requirement, state that briefly and explain the closest relevant evidence.

    Examples:
    - Analyze and design solutions to business problems -> Redesigned Al Masaood LLC insurance department’s existing vehicle inventory platform to streamline insurance processes.
    - Test, review and deploy code quickly -> Learned code testing in CS300 and CS400. Constructed automated CI/CD pipelines to deploy app updates for Flux.
    - Research, learn and share new techniques for solving complex engineering problems -> Encountered and learnt Iroh, a library for peer-2-peer networking, and built a decentralized video calling application using Iroh as a p2p network transport.

    Resume:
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
        for skill in creationEnvironment.jobListingRequirements {
            let sugg = try? await generateWritingSuggestion(
                for: skill.description,
                session: session
            )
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
