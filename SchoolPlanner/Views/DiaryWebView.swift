import SwiftUI
import WebKit

struct DiaryWebView: UIViewRepresentable {
    let url: URL
    var onData: ([DiaryLesson]) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onData: onData) }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        let ucc = WKUserContentController()
        ucc.add(context.coordinator, name: "diary")
        ucc.addUserScript(WKUserScript(source: Self.injectJS,
                                       injectionTime: .atDocumentEnd,
                                       forMainFrameOnly: true))
        config.userContentController = ucc

        let web = WKWebView(frame: .zero, configuration: config)
        web.navigationDelegate = context.coordinator
        web.load(URLRequest(url: url))
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKScriptMessageHandler, WKNavigationDelegate {
        let onData: ([DiaryLesson]) -> Void
        init(onData: @escaping ([DiaryLesson]) -> Void) { self.onData = onData }

        func userContentController(_ ucc: WKUserContentController,
                                   didReceive message: WKScriptMessage) {
            guard let body = message.body as? String,
                  let data = body.data(using: .utf8),
                  let lessons = try? JSONDecoder().decode([DiaryLesson].self, from: data)
            else { return }
            onData(lessons)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            webView.evaluateJavaScript("window.__diaryScan && window.__diaryScan()")
        }
    }

    static let injectJS = """
    window.__diaryScan = function () {
      const out = [];
      document.querySelectorAll('.dnevnik-day').forEach(dayEl => {
        const titleEl = dayEl.querySelector('.dnevnik-day__title');
        const dayTitle = titleEl ? titleEl.innerText.trim() : '';
        const lessonsEl = dayEl.querySelector('.dnevnik-day__lessons');
        if (!lessonsEl) return;
        const lessonEls = lessonsEl.querySelectorAll(':scope > div');
        lessonEls.forEach(le => {
          const text = le.innerText || '';
          const timeMatch = text.match(/(\\d{2}:\\d{2})\\s*[-–]\\s*(\\d{2}:\\d{2})/);
          const time = timeMatch ? timeMatch[1] + '–' + timeMatch[2] : '';
          const numMatch = text.match(/^\\s*(\\d+)\\s*\\./m);
          const n = numMatch ? parseInt(numMatch[1]) : 0;
          const subjectEl = le.querySelector('a, .dnevnik-lesson__subject, .subject, b, strong');
          const subject = subjectEl ? subjectEl.innerText.trim() : '';

          const gradeEl = le.querySelector('.dnevnik-mark, .mark, [class*="mark"]');
          let grade = null;
          if (gradeEl) {
            const gm = gradeEl.innerText.match(/\\b([2-5])\\b/);
            if (gm) grade = parseInt(gm[1]);
          }

          const topicMatch = text.match(/Тема урока:\\s*([^\\n]+)/);
          const topic = topicMatch ? topicMatch[1].trim() : '';

          let hw = '';
          let lines = text.split('\\n').map(s => s.trim()).filter(Boolean);
          const topicIdx = lines.findIndex(l => l.startsWith('Тема урока:'));
          let endIdx = topicIdx >= 0 ? topicIdx : lines.length;
          let startIdx = 0;
          for (let i = 0; i < endIdx; i++) {
            if (lines[i].includes(subject) || lines[i].match(/\\d{2}:\\d{2}/)) startIdx = i + 1;
          }
          let hwLines = lines.slice(startIdx, endIdx)
            .filter(l => !l.includes('Онлайн-урок'))
            .map(l => l.replace(/^Общее задание:\\s*/, '').replace(/^Индивидуальное домашнее задание:\\s*/, ''));
          hw = hwLines.join(' ').replace(/\\s+/g, ' ').trim();

          out.push({ day: dayTitle, n, time, subject, homework: hw, topic, grade });
        });
      });
      window.webkit.messageHandlers.diary.postMessage(JSON.stringify(out));
    };
    """
}
