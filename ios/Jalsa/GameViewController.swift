import Combine
import UIKit
import WebKit

/// يعرض اللعبة من الملفات المرفقة داخل التطبيق، فتشتغل بدون نت.
final class GameViewController: UIViewController {
    private var webView: WKWebView!
    private var themeSubscription: AnyCancellable?
    private var isLightTheme = false

    // الصفحة نفسها تختار ألوانها، فلون نص شريط الحالة يتبع theme-color.
    override var preferredStatusBarStyle: UIStatusBarStyle { isLightTheme ? .darkContent : .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()

        let configuration = WKWebViewConfiguration()
        configuration.setURLSchemeHandler(BundledSiteHandler(), forURLScheme: BundledSiteHandler.scheme)
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        configuration.userContentController.addUserScript(
            WKUserScript(source: Self.pageSetup, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        configuration.userContentController.add(HapticsHandler(), name: HapticsHandler.name)

        webView = WKWebView(frame: view.bounds, configuration: configuration)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.navigationDelegate = self
        webView.uiDelegate = self
        // الصفحة تحسب مساحة النوتش بنفسها عن طريق safe-area-inset.
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.isOpaque = false
        view.addSubview(webView)

        apply(themeColor: UIColor(named: "LaunchBackground"))
        themeSubscription = webView.publisher(for: \.themeColor).sink { [weak self] color in
            self?.apply(themeColor: color)
        }

        webView.load(URLRequest(url: BundledSiteHandler.home))
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // الجولات فيها عدّاد وما أحد يلمس الشاشة، فما نخليها تنطفي.
        UIApplication.shared.isIdleTimerDisabled = true
    }

    private func apply(themeColor: UIColor?) {
        // أثناء التنقل بين اللغتين ترجع القيمة nil، فنبقى على آخر لون.
        guard let themeColor else { return }
        view.backgroundColor = themeColor
        webView.backgroundColor = themeColor
        webView.underPageBackgroundColor = themeColor

        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0
        themeColor.getRed(&red, green: &green, blue: &blue, alpha: nil)
        isLightTheme = (red + green + blue) / 3 > 0.5
        setNeedsStatusBarAppearanceUpdate()
    }

    /// يكمّل شيئين تعتمد فيهم الصفحة على المتصفح: تذكّر اللغة الإنجليزية (الصفحة تسويه على https فقط)،
    /// والاهتزاز (navigator.vibrate غير موجود في iOS).
    private static let pageSetup = """
    (function () {
      try {
        if (location.pathname === '/' && localStorage.getItem('jalsa_lang') === '"en"') location.replace('/en/');
      } catch (e) {}
      navigator.vibrate = function (ms) {
        window.webkit.messageHandlers.\(HapticsHandler.name).postMessage(typeof ms === 'number' ? ms : 40);
        return true;
      };
    })();
    """
}

extension GameViewController: WKNavigationDelegate, WKUIDelegate {
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction) async -> WKNavigationActionPolicy {
        guard let url = action.request.url, let scheme = url.scheme, ["http", "https"].contains(scheme) else {
            return .allow
        }
        // الروابط الخارجية (واتساب، سياسة الخصوصية) تفتح برا اللعبة.
        _ = await UIApplication.shared.open(url)
        return .cancel
    }

    // إذا أغلق iOS صفحة اللعبة بسبب الذاكرة، نرجّعها بدل شاشة فاضية.
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        webView.reload()
    }
}
