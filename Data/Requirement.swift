//
//  Requirement.swift
//  Swift Challenge 2026
//
//  Created by Rehatbir Singh on 2/8/26.
//

import Foundation
import FoundationModels

@Generable
enum RequirementPriority: Int, Codable {
    case low = 1
    case medium = 2
    case high = 3
}

@Generable
struct Requirement: Equatable, Hashable, Codable {
    @Guide(description: "Brief description of the skill or experience required")
    var description: String

    let priority: RequirementPriority
}
