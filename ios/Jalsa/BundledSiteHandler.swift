import UniformTypeIdentifiers
import WebKit

/// يقدّم ملفات اللعبة المرفقة على عنوان ثابت (jalsa://app/)،
/// عشان تنحفظ الأسماء والنتائج وتشتغل الروابط النسبية مثل «en/».
final class BundledSiteHandler: NSObject, WKURLSchemeHandler {
    static let scheme = "jalsa"
    static let home = URL(string: "jalsa://app/")!

    private let root = Bundle.main.bundleURL.standardizedFileURL

    func webView(_ webView: WKWebView, start task: WKURLSchemeTask) {
        guard let url = task.request.url, let file = file(for: url), let data = try? Data(contentsOf: file) else {
            task.didFailWithError(URLError(.fileDoesNotExist))
            return
        }
        let type = UTType(filenameExtension: file.pathExtension)?.preferredMIMEType ?? "application/octet-stream"
        let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: [
            "Content-Type": type.hasPrefix("text/") ? "\(type); charset=utf-8" : type,
            "Content-Length": "\(data.count)",
            "Cache-Control": "no-cache",
        ])!
        task.didReceive(response)
        task.didReceive(data)
        task.didFinish()
    }

    func webView(_ webView: WKWebView, stop task: WKURLSchemeTask) {}

    private func file(for url: URL) -> URL? {
        let path = url.path.isEmpty || url.path == "/" ? "index.html" : url.path
        var file = root.appendingPathComponent(path).standardizedFileURL
        if url.hasDirectoryPath && file.lastPathComponent != "index.html" { file.appendPathComponent("index.html") }
        return file.path.hasPrefix(root.path + "/") ? file : nil
    }
}
