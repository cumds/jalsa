import XCTest
import WebKit
@testable import Jalsa

final class JalsaTests: XCTestCase {
    @MainActor func web(_ v: UIView) -> WKWebView? {
        if let w = v as? WKWebView { return w }
        for s in v.subviews { if let w = web(s) { return w } }
        return nil
    }
    @MainActor func window() -> UIWindow {
        UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows).first { $0.isKeyWindow }!
    }
    @MainActor func shot(_ n: String) {
        let w = window()
        let d = UIGraphicsImageRenderer(bounds: w.bounds).pngData { _ in w.drawHierarchy(in: w.bounds, afterScreenUpdates: true) }
        try! d.write(to: URL(fileURLWithPath: "/tmp/shots/\(n).png"))
    }
    @MainActor func log(_ s: String) {
        let u = URL(fileURLWithPath: "/tmp/shots/log.txt")
        let old = (try? String(contentsOf: u, encoding: .utf8)) ?? ""
        try! (old + s + "\n").write(to: u, atomically: true, encoding: .utf8)
    }
    @MainActor func js(_ w: WKWebView, _ s: String) async throws -> Any? {
        try await w.callAsyncJavaScript(s, contentWorld: .page)
    }
    /// waits until the page whose path is given has finished loading
    @MainActor func loaded(_ w: WKWebView, _ path: String) async {
        let start = Date()
        while Date().timeIntervalSince(start) < 120 {
            if !w.isLoading, w.url?.absoluteString == "jalsa://app" + path,
               (try? await js(w, "return document.readyState === 'complete' && !!document.getElementById('lng')")) as? Bool == true {
                log("loaded \(path) in \(Int(Date().timeIntervalSince(start)))s"); return
            }
            await wait(0.5)
        }
        log("TIMEOUT \(path) at \(String(describing: w.url)) loading=\(w.isLoading)"); XCTFail("timeout \(path)")
    }
    func wait(_ s: Double) async { try? await Task.sleep(nanoseconds: UInt64(s * 1e9)) }

    @MainActor func testGame() async throws {
        let w = web(window())!
        await loaded(w, "/"); await wait(20)
        _ = try await js(w, "store.set('jalsa_theme','light')"); w.reload(); await wait(1); await loaded(w, "/"); await wait(6)
        shot("1-splash-light"); log("splash style \(window().rootViewController!.preferredStatusBarStyle.rawValue) (1=light text)")
        _ = try await js(w, "closeSplash()"); await wait(3); log("after splash style \(window().rootViewController!.preferredStatusBarStyle.rawValue) (3=dark text)")
        _ = try await js(w, "go('s-modes')"); await wait(2)
        _ = try await js(w, "scrollTo(0,330)"); await wait(3); shot("2-scroll-light")
        let q = "const R=e=>e.getBoundingClientRect(),t=R(document.querySelector('.tools')),x=R(document.getElementById('tabs'));return JSON.stringify({scroll:scrollY,toolsBottom:t.bottom,tabsTop:x.top})"
        log("\(try await js(w, q) ?? "")")
        _ = try await js(w, "document.getElementById('thm').click()"); await wait(2); shot("3-scroll-dark")
        _ = try await js(w, "document.getElementById('lng').click()"); await loaded(w, "/en/"); await wait(6); _ = try await js(w, "closeSplash();go('s-modes')"); await wait(3)
        _ = try await js(w, "scrollTo(0,330)"); await wait(3); shot("4-scroll-en"); log("\(try await js(w, q) ?? "")")
    }
    @MainActor func testPersistence() async throws { // runs in a second launch
        let w = web(window())!
        await loaded(w, "/")
        let probe = try await js(w, "return localStorage.getItem('probe')") as? String
        XCTAssertEqual(probe, "1")
        log("second launch \(w.url!) probe=\(try await js(w, "return localStorage.getItem('probe')+' '+theme") ?? "nil")")
    }
}
