//
//  JobListingView.swift
//  Swift Challenge 2026
//
//  Created by Rehatbir Singh on 1/10/26.
//

import SwiftUI

struct JobListingView: View {
    private static let minContentLength: Int = 100

    @State private var jobListingContent = ""

    var body: some View {
        VStack(alignment: .leading) {
            Text(
                "Copy and paste the job description here (minimum \(Self.minContentLength) characters)."
            )
                .foregroundStyle(.secondary)

            TextEditor(text: $jobListingContent)
                .clipShape(.rect(cornerRadius: 18))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(.clear)
                        .stroke(.secondary)
                )
        }
        .navigationTitle("Job Listing")
        .toolbar {
            NavigationLink(
                "Next",
                value: CreationDestination.processJobListing(listingContent: jobListingContent)
            )
            .buttonStyle(.glassProminent)
            .disabled(jobListingContent.count < Self.minContentLength)
        }
        .padding([.horizontal, .bottom])
    }
}

#Preview {
    NavigationStack {
        JobListingView()
    }
}
