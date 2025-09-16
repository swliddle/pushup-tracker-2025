//
//  MessageComposeView.swift
//  Pushup Tracker 2025
//
//  Created by Steve Liddle on 10/27/21.
//

import SwiftUI
import MessageUI

//
// UIKit has a MFMessageComposeViewController for setting up a text message that the user
// can send.  We can't automatically send a text message (imagine the trust you'd have to
// place in a developer to let an app automatically send a text message!) but we can at
// least compose a default text message that the user can choose to send.
//
// Because that ViewController is a UIKit thing, we need to interface to UIKit from SwiftUI.
// In WebView.swift we show how to interface a single UIKit widget into the SwiftUI View
// hierarchy.  Here, we have a UIKit ViewController we need to integrate, so we adopt the
// UIViewControllerRepresentable protocol.  There's a little more going on because in addition
// to creating and updating the ViewController, we also need to coordinate responses from
// the ViewController into our SwiftUI MVC architecture.
//
// We need a list of recipients for the text message, a text body (a String), and a
// completion handler to notify when the user has chosen to send the message (or to dismiss
// the ViewController without sending).  We pass the completion handler to a nested class,
// Coordinator, and let it notify the completion handler when the user has dismissed the
// UIKit ViewController.
//
// See https://stackoverflow.com/a/65485462/270486
struct MessageComposeView: UIViewControllerRepresentable {
    typealias CompletionHandler = (_ messageSent: Bool) -> Void

    let recipients: [String]?
    let body: String?
    let completion: CompletionHandler?

    func makeUIViewController(context: Context) -> UIViewController {
        // If the device can't send text messages, there's no use proceeding
        guard MFMessageComposeViewController.canSendText() else {
            return UIHostingController(rootView: messagesUnavailableView)
        }

        // Create the UIKit ViewController
        let controller = MFMessageComposeViewController()

        // Tell it our coordinator will handle any back-and-forth between UIKit and SwiftUI.
        // This is called "becoming the delegate".  The nested coordinator instance serves
        // as the MessageCompose ViewController's "delegate", so it gets notified when the
        // user dismisses the ViewController.
        controller.messageComposeDelegate = context.coordinator

        // Pass along the given recipients and message body
        controller.recipients = recipients
        controller.body = body

        return controller
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        // Nothing for us to update -- ignore.
    }

    func makeCoordinator() -> Coordinator {
        // Build the nested Coordinator and give it the completion handler we received
        Coordinator(completion: completion)
    }

    // The nested Coordinator implements MFMessageComposeViewControllerDelegate so it can
    // be called when the user dismisses the ViewController (by sending or canceling the message).
    class Coordinator: NSObject, MFMessageComposeViewControllerDelegate {
        private let completion: CompletionHandler?

        init(completion: CompletionHandler?) {
            self.completion = completion
        }

        // Handle the one delegate method we need to handle and call our completion handler
        func messageComposeViewController(
            _ controller: MFMessageComposeViewController,
            didFinishWith result: MessageComposeResult
        ) {
            controller.dismiss(animated: true, completion: nil)
            completion?(result == .sent)
        }
    }

    // If messages can't be sent from this device, let's display something sensible to the user
    var messagesUnavailableView: some View {
        VStack {
            Image(systemName: "xmark.octagon")
                .font(.system(size: 64))
                .foregroundColor(.red)
            Text("Text messages unavailable")
                .font(.system(size: 24))
        }
    }
}

struct MessageComposeView_Previews: PreviewProvider {
    static var previews: some View {
        MessageComposeView(
            recipients: ["801-555-1212"],
            body: "I've completed 300 push-ups",
            completion: nil
        )
    }
}
