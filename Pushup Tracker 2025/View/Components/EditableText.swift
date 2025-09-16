//
//  EditableText.swift
//  Pushup Tracker 2025
//
//  Created by Steve Liddle on 10/28/21.
//

import SwiftUI

//
// Usually I put extensions in their own file.  But in this case, it's only
// used here to convert an Alignment instance to a TextAlignment instance,
// so I tucked it in at the top of this file.
//
extension TextAlignment {
    var alignment: Alignment {
        self == .leading ? .leading : .trailing
    }
}

//
// This is a fancy little idea I picked up from Paul Hegarty, who has taught Stanford's
// iOS class.  Here we have a View that can be in one of two modes: view or edit.  When
// viewing, it's just a simple Text widget.  When editing, it's a TextView widget (which
// allows for the user to make changes).
//
// The main idea is to stack a Text View on top of a TextEdit View.  If we're editing,
// we don't display the Text View.  If we're viewing, we make the TextEdit View fully
// transparent and disable it so the user can't edit with it.
//
// The transition from editing to viewing and vice versa animates a little funny (the
// Views slide in and out), but we could modify that if we wanted to.  We probably should
// just eliminate any animation on these transitions.
//
// The onChanged handler is needed to keep the text we're editing in sync with the Model.
// We use a state var to capture the edited text.  If the user wants to save the changes,
// somebody will need to read that state var to see what the user changed.
//
// See PushupRecordView for an example of how to use EditableText.
//
struct EditableText: View {
    var text: String = ""
    var isEditing: Bool
    var textAlignment: TextAlignment
    var onChanged: (String) -> Void

    @State private var editableText: String = ""

    var body: some View {
        ZStack(alignment: textAlignment.alignment) {
            TextField(text, text: $editableText, onEditingChanged: { began in
                callOnChangedIfChanged()
            })
                .multilineTextAlignment(textAlignment)
                .opacity(isEditing ? 1 : 0)
                .disabled(!isEditing)

            if !isEditing {
                Text(text)
                    .multilineTextAlignment(textAlignment)
                    .onAppear {
                        // any time we move from editable to non-editable
                        // we want to report any changes that happened to the text
                        // while were editable
                        // (i.e. we never "abandon" changes)
                        callOnChangedIfChanged()
                    }
            }
        }
        .onAppear { editableText = text }
    }

    // Only invoke the onChanged handler if the user has actually made a change
    func callOnChangedIfChanged() {
        if editableText != text {
            onChanged(editableText)
        }
    }
}
