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
        await loaded(w, "/"); await wait(1)
        shot("1-splash")
        let info = try await js(w, """
        window.__errs=[];addEventListener('error',e=>__errs.push(e.message));
                return JSON.stringify({url:location.href,secure:isSecureContext,share:!!navigator.share,clip:!!navigator.clipboard,
          canShare:!!(navigator.canShare&&navigator.canShare({files:[new File([new Blob(['x'])],'a.png',{type:'image/png'})]})),
          audioSession:navigator.audioSession&&navigator.audioSession.type,
          fonts:[...document.fonts].map(f=>f.family+f.weight+f.status).join(','),vib:navigator.vibrate(40),
          safeTop:getComputedStyle(document.body).paddingTop,w:innerWidth,h:innerHeight,sw:document.documentElement.scrollWidth})
        """)
        log("info \(info!)")
        _ = try await js(w, "localStorage.setItem('probe','1')")
        _ = try await js(w, "document.getElementById('splash').click()"); await wait(1.5)
        _ = try await js(w, "players=['سعد','نورة','فهد','ريم'];store.set('jalsa_players',players);")
        shot("2-home")
        _ = try await js(w, "go('s-modes')"); await wait(1.5); shot("3-modes")
        _ = try await js(w, "mqSel=['سعد','نورة'];mqStart();mqTap(0);mqTap(5);mqTap(1);mqTap(9);"); await wait(1.5); shot("4-miqtar")
        _ = try await js(w, "tally['سعد']=3;tally['نورة']=1;document.getElementById('toCard').onclick()"); await wait(2); shot("5-card")
        _ = try await js(w, "document.getElementById('thm').click()"); await wait(1); shot("6-light")
        log("light style \(window().rootViewController!.preferredStatusBarStyle.rawValue)")
        _ = try await js(w, "localStorage.setItem('probe','1');document.getElementById('lng').click()"); await loaded(w, "/en/"); await wait(1)
        log("after lang \(w.url!) \(try await js(w, "return document.title+' '+localStorage.getItem('probe')+' '+[...document.fonts].filter(f=>f.status==='error').length") ?? "")")
        shot("7-english")
        w.load(URLRequest(url: BundledSiteHandler.home)); await wait(1); await loaded(w, "/en/")
        log("relaunch keeps english \(w.url!)")
        _ = try await js(w, "document.getElementById('lng').click()"); await loaded(w, "/")
        log("js errors \(try await js(w, "return JSON.stringify(window.__errs||[])") ?? "")")
        log("back to arabic \(w.url!)")
    }
    @MainActor func testPersistence() async throws { // runs in a second launch
        let w = web(window())!
        await loaded(w, "/")
        let probe = try await js(w, "return localStorage.getItem('probe')") as? String
        XCTAssertEqual(probe, "1")
        log("second launch \(w.url!) probe=\(try await js(w, "return localStorage.getItem('probe')+' '+theme") ?? "nil")")
    }
}
