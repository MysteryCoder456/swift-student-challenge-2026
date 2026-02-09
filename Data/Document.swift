//
//  Document.swift
//  Swift Challenge 2026
//
//  Created by Rehatbir Singh on 1/24/26.
//

import Foundation
import SwiftData

@Model
class Document {
    typealias ID = UUID

    @Attribute(.unique) var id: UUID
    var name: String
    var createdOn: Date

    var jobListingContent: String
    var jobListingRequirements: [Requirement]
    var resumeContent: String
    var writingSuggestions: [String]

    var draftedContent: AttributedString
    var coverageAnalysis: [RequirementCoverage] = []

    init(
        name: String,
        jobListingContent: String,
        jobListingRequirements: [Requirement],
        resumeContent: String,
        writingSuggestions: [String]
    ) {
        id = UUID()
        self.name = name
        createdOn = Date.now

        self.jobListingContent = jobListingContent
        self.jobListingRequirements = jobListingRequirements
        self.resumeContent = resumeContent
        self.writingSuggestions = writingSuggestions

        draftedContent = "Lorem ipsum dolor sit amet consectetur adipiscing elit. Sit amet consectetur adipiscing elit quisque faucibus ex. Adipiscing elit quisque faucibus ex sapien vitae pellentesque."
    }
}
