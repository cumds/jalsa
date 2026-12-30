import XCTest
import WebKit
@testable import Jalsa

/// يمر على شاشات المتجر، وعند كل شاشة ينتظر السكربت اللي برا يصوّر المحاكي.
final class JalsaTests: XCTestCase {
    @MainActor func web(_ v: UIView) -> WKWebView? {
        if let w = v as? WKWebView { return w }
        for s in v.subviews { if let w = web(s) { return w } }
        return nil
    }
    func wait(_ s: Double) async { try? await Task.sleep(nanoseconds: UInt64(s * 1e9)) }

    @MainActor func testShots() async throws {
        let fm = FileManager.default
        let lang = try String(contentsOfFile: "/tmp/shots/lang", encoding: .utf8).trimmingCharacters(in: .whitespacesAndNewlines)
        let src = try String(contentsOfFile: "/tmp/shots/scenes.js", encoding: .utf8)
        let window = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows).first { $0.isKeyWindow }!
        let w = web(window)!
        let path = lang == "en" ? "/en/" : "/"
        if lang == "en" { w.load(URLRequest(url: URL(string: "jalsa://app/en/")!)) }
        var ready = false
        for _ in 0..<240 where !ready {
            await wait(0.5)
            guard !w.isLoading, w.url?.absoluteString == "jalsa://app" + path else { continue }
            ready = (try? await w.callAsyncJavaScript("return document.readyState==='complete' && !!document.getElementById('lng')", contentWorld: .page)) as? Bool == true
        }
        XCTAssertTrue(ready)
        var log = ""
        for name in ["home", "modes", "spy", "taboo", "draw", "wheel", "mq", "card"] {
            do {
                let r = try await w.callAsyncJavaScript(src, arguments: ["name": name], contentWorld: .page)
                log += "\(r ?? "nil")\n"
            } catch { log += "\(name) ERROR \(error)\n"; XCTFail(name) }
            await wait(4)
            fm.createFile(atPath: "/tmp/shots/req-\(name)", contents: nil)
            for _ in 0..<120 where !fm.fileExists(atPath: "/tmp/shots/ok-\(name)") { await wait(0.25) }
        }
        try log.write(toFile: "/tmp/shots/scenes.log", atomically: true, encoding: .utf8)
    }
}
