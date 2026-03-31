//
//  ScrollTrackingTextEditor.swift
//  Swift Challenge 2026
//
//  Created by ChatGPT on 2/14/26.
//

import SwiftUI
import UIKit

struct ScrollTrackingTextEditor: UIViewRepresentable {
    @Binding var text: AttributedString
    var onScroll: (CGPoint) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()

        textView.delegate = context.coordinator
        textView.isScrollEnabled = true
        textView.backgroundColor = .clear
        textView.textColor = .label

        // 1. System body font, matches SwiftUI TextEditor
        textView.font = UIFont.preferredFont(forTextStyle: .body)
        textView.adjustsFontForContentSizeCategory = true
        textView.typingAttributes[.font] = UIFont.preferredFont(forTextStyle: .body)
        textView.typingAttributes[.foregroundColor] = UIColor.label

        // 2. Match internal padding
        textView.textContainerInset = UIEdgeInsets(top: 8, left: 0, bottom: 8, right: 0)
        textView.textContainer.lineFragmentPadding = 5

        return textView
    }

    func updateUIView(_ uiView: UITextView, context _: Context) {
        let mutable = NSMutableAttributedString(attributedString: NSAttributedString(text))

        mutable.addAttribute(
            .font,
            value: UIFont.preferredFont(forTextStyle: .body),
            range: NSRange(location: 0, length: mutable.length)
        )
        mutable.addAttribute(
            .foregroundColor,
            value: UIColor.label,
            range: NSRange(location: 0, length: mutable.length)
        )

        if uiView.attributedText != mutable {
            uiView.attributedText = mutable
        }
    }

    class Coordinator: NSObject, UITextViewDelegate {
        var parent: ScrollTrackingTextEditor

        init(_ parent: ScrollTrackingTextEditor) {
            self.parent = parent
        }

        func textViewDidChange(_ textView: UITextView) {
            parent.text = AttributedString(textView.attributedText)
        }

        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            parent.onScroll(scrollView.contentOffset)
        }
    }
}
