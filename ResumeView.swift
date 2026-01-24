//
//  ResumeView.swift
//  Swift Challenge 2026
//
//  Created by Rehatbir Singh on 1/24/26.
//

import FilePicker
import PDFKit
import SwiftUI

struct ResumeView: View {
    @EnvironmentObject private var creationEnvironment: CreationEnvironment

    @State private var isShowingAlert = false
    @State private var alertContent = ""

    private func onResumePicked(_ urls: [URL]) {
        guard let url = urls.first else { return }
        guard let doc = PDFDocument(url: url) else {
            isShowingAlert = true
            alertContent = "The picked file is not a PDF document."
            return
        }
        guard let resumeContent = doc.string else {
            isShowingAlert = true
            alertContent = "The picked PDF document does not contain any text."
            return
        }

        creationEnvironment.navPath.append(.processResume(
            resumeContent: resumeContent
        ))
    }

    var body: some View {
        VStack {
            VStack(alignment: .leading) {
                // Makes the VStack span the screen horizontally
                HStack {
                    Spacer()
                }

                Text("Pick out a resume that aligns with the job you're applying for (PDFs only).")
                    .foregroundStyle(.secondary)
            }

            Spacer()
            FilePicker(
                types: [.pdf],
                allowMultiple: false,
                title: "Pick Résumé",
                onPicked: onResumePicked
            )
            Spacer()
        }
        .navigationTitle("Resume")
        .padding(.horizontal)
        .alert("Oops...", isPresented: $isShowingAlert) {} message: {
            Text(alertContent)
        }
    }
}

#Preview {
    NavigationStack {
        ResumeView()
    }
}
