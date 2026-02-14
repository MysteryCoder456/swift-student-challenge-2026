//
//  CoverageAnalyzer.swift
//  Swift Challenge 2026
//
//  Created by Rehatbir Singh on 2/8/26.
//

import Foundation
import FoundationModels
import SwiftUI

@Generable
enum CoverageLevel: Codable {
    case notAddressed
    case implicit
    case explicit

    var label: some View {
        switch self {
        case .notAddressed:
            Label("Not Addressed", systemImage: "exclamationmark.2")
                .foregroundStyle(.red)
        case .implicit:
            Label("Implicitly Addressed", systemImage: "exclamationmark")
                .foregroundStyle(.orange)
        case .explicit:
            Label("Explicitly Addressed", systemImage: "checkmark")
                .foregroundStyle(.green)
        }
    }
}

@Generable
struct RequirementCoverage: Codable {
    @Guide(description: "How well does the cover letter address a requirement.")
    let coverageLevel: CoverageLevel

    @Guide(description: "Short, brief justification for why you chose this coverage level.")
    let justification: String

    @Guide(description: "Zero-indexed number of the first line that covers this requirement. Include blank lines as a line. If this requirement has not been addressed, return 'nil'.")
    let location: Int?
}

@Generable
struct CoverageAnalyzerResponse {
    let coverage: [RequirementCoverage]
}

final class CoverageAnalyzer {
    private let modelInstructions: Instructions
    private let modelSession: LanguageModelSession

    init(jobRequirements: [Requirement]) {
        modelInstructions = Instructions {
            "You are a professional career advisor who must strictly evaluate how well a drafted cover letter addresses a job's requirements."
            "You will initially be given a list of job requirements and be repeatedly given cover letter drafts."
            "For EACH requirement, determine how the cover letter addresses it."

            """
            Coverage level meanings:
            - Not addressed: The requirement is not mentioned or cannot be reasonably inferred.
            - Implicit: The requirement is hinted at or loosely referenced, but not clearly tied to a specific experience, action, or example.
            - Explicit: The requirement is clearly addressed with a specific experience, action, or accomplishment from the writer.
            """

            """
            For each requirement, also provide a short justification explaining WHY you chose that level and a brief suggestion to improve in one sentence.
            The justification must reference specific words, phrases, or ideas from the cover letter and requirements.
            Omit the sentence subject when writing justifications, i.e., do NOT start them with "The cover letter ...".
            Do NOT critique writing quality.
            """

            """
            Rules:
            - Do not invent experiences.
            - Do not assume intent.
            - If unsure, choose the lower coverage level.
            - Never use personal pronouns like "me" or "my".
            """

            "Job requirements:"
            jobRequirements
        }

        modelSession = LanguageModelSession(instructions: modelInstructions)
        modelSession.prewarm()
    }

    func analyze(draft: String) async throws -> [RequirementCoverage] {
        let response = try await modelSession.respond(
            to: "Draft:\n\n\(draft)",
            generating: CoverageAnalyzerResponse.self
        )
        return response.content.coverage
    }
}
