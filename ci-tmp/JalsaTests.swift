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
    func wait(_ s: Double) async { try? await Task.sleep(nanoseconds: UInt64(s * 1e9)) }

    @MainActor func testGame() async throws {
        await wait(5)
        let w = web(window())!
        shot("1-splash")
        let info = try await js(w, """
        window.__errs=[];addEventListener('error',e=>__errs.push(e.message));
        await document.fonts.ready;
        return JSON.stringify({url:location.href,secure:isSecureContext,share:!!navigator.share,clip:!!navigator.clipboard,
          canShare:!!(navigator.canShare&&navigator.canShare({files:[new File([new Blob(['x'])],'a.png',{type:'image/png'})]})),
          audioSession:navigator.audioSession&&navigator.audioSession.type,
          fonts:[...document.fonts].map(f=>f.family+f.weight+f.status).join(','),vib:navigator.vibrate(40),
          safeTop:getComputedStyle(document.body).paddingTop,w:innerWidth,h:innerHeight,sw:document.documentElement.scrollWidth})
        """)
        log("info \(info!)")
        _ = try await js(w, "document.getElementById('splash').click()"); await wait(1.5)
        _ = try await js(w, "players=['سعد','نورة','فهد','ريم'];store.set('jalsa_players',players);")
        shot("2-home")
        _ = try await js(w, "go('s-modes')"); await wait(1.5); shot("3-modes")
        _ = try await js(w, "mqSel=['سعد','نورة'];mqStart();mqTap(0);mqTap(5);mqTap(1);mqTap(9);"); await wait(1.5); shot("4-miqtar")
        _ = try await js(w, "tally['سعد']=3;tally['نورة']=1;document.getElementById('toCard').onclick()"); await wait(2); shot("5-card")
        _ = try await js(w, "document.getElementById('thm').click()"); await wait(1); shot("6-light")
        log("light style \(window().rootViewController!.children.first?.preferredStatusBarStyle.rawValue ?? -1)")
        _ = try await js(w, "localStorage.setItem('probe','1');document.getElementById('lng').click()"); await wait(3)
        log("after lang \(w.url!) \(try await js(w, "return document.title+' '+localStorage.getItem('probe')+' '+[...document.fonts].filter(f=>f.status==='error').length") ?? "")")
        shot("7-english")
        w.load(URLRequest(url: BundledSiteHandler.home)); await wait(3)
        log("relaunch keeps english \(w.url!)")
        _ = try await js(w, "document.getElementById('lng').click()"); await wait(3)
        log("back to arabic \(w.url!)")
    }
    @MainActor func testPersistence() async throws { // runs in a second launch
        await wait(4)
        let w = web(window())!
        log("second launch \(w.url!) probe=\(try await js(w, "return localStorage.getItem('probe')+' '+theme") ?? "nil")")
    }
}
