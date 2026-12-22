import UIKit
import WebKit

/// يحوّل طلب الاهتزاز من الصفحة إلى اهتزاز الآيفون.
final class HapticsHandler: NSObject, WKScriptMessageHandler {
    static let name = "haptics"

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        let milliseconds = (message.body as? NSNumber)?.intValue ?? 0
        UIImpactFeedbackGenerator(style: milliseconds >= 100 ? .heavy : .medium).impactOccurred()
    }
}
