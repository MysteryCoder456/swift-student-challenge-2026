//
//  ResumeView.swift
//  Swift Challenge 2026
//
//  Created by Rehatbir Singh on 1/24/26.
//

import PDFKit
import SwiftUI

struct ResumeView: View {
    @EnvironmentObject private var creationEnvironment: CreationEnvironment

    @State private var isShowingFilePicker = false
    @State private var isShowingAlert = false
    @State private var alertContent = ""

    // FIXME: FilePicker callback isn't called on macOS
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

                Text("Pick out a résumé that aligns with the job you're applying for (PDFs only).")
                    .foregroundStyle(.secondary)
            }

            Spacer()
            Button("Pick Résumé") {
                isShowingFilePicker = true
            }
            Spacer()
        }
        .navigationTitle("Résumé")
        .padding(.horizontal)
        .alert("Oops...", isPresented: $isShowingAlert) {} message: {
            Text(alertContent)
        }
        .fileImporter(
            isPresented: $isShowingFilePicker,
            allowedContentTypes: [.pdf],
            allowsMultipleSelection: false
        ) { result in
            guard let urls = try? result.get() else { return }
            onResumePicked(urls)
        }
    }
}

#Preview {
    NavigationStack {
        ResumeView()
    }
}
