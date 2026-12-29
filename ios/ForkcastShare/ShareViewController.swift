import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// Takes a shared AI chat reply and leaves it for the app, which opens the
/// review the next time it comes forward. Nothing leaves the iPhone.
@objc(ShareViewController)
final class ShareViewController: UIViewController {
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .clear
    let type = UTType.plainText.identifier
    let items = (extensionContext?.inputItems as? [NSExtensionItem]) ?? []
    let item = items.flatMap { $0.attachments ?? [] }.first { $0.hasItemConformingToTypeIdentifier(type) }
    guard let item else { return show(saved: false) }
    item.loadItem(forTypeIdentifier: type) { [weak self] value, _ in
      let text = (value as? String) ?? (value as? Data).flatMap { String(data: $0, encoding: .utf8) } ?? ""
      let meal = text.contains("{") && text.contains("}")
      if meal { DaySnapshot.store?.set(text, forKey: DaySnapshot.sharedText) }
      DispatchQueue.main.async { self?.show(saved: meal && DaySnapshot.store != nil) }
    }
  }

  private func show(saved: Bool) {
    let host = UIHostingController(rootView: ShareCard(saved: saved) { [weak self] in
      self?.extensionContext?.completeRequest(returningItems: nil)
    })
    host.view.backgroundColor = .clear
    addChild(host)
    host.view.frame = view.bounds
    host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    view.addSubview(host.view)
    host.didMove(toParent: self)
  }
}

private struct ShareCard: View {
  let saved: Bool
  let done: () -> Void

  var body: some View {
    VStack(spacing: 12) {
      Image(systemName: saved ? "checkmark.circle.fill" : "text.badge.xmark")
        .font(.system(size: 44)).foregroundStyle(saved ? Color.green : Color.orange).accessibilityHidden(true)
      Text(saved ? "Your meal is waiting" : "No meal in there")
        .font(.system(.title2, design: .rounded).weight(.bold))
      Text(saved ? "Open Forkcast to check it and save." : "Share the reply that has the code block in it. Forkcast’s prompt makes the AI write one.")
        .font(.system(.body, design: .rounded)).foregroundStyle(.secondary).multilineTextAlignment(.center)
      Button(action: done) {
        Text("Done").font(.system(.headline, design: .rounded)).frame(maxWidth: .infinity, minHeight: 50)
      }
      .buttonStyle(.borderedProminent).buttonBorderShape(.capsule).tint(Color(red: 0.76, green: 0.25, blue: 0.09)).padding(.top, 8)
    }
    .padding(28)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color(uiColor: .systemBackground))
  }
}
