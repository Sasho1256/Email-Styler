//
//  ContentView.swift
//  Email Styler
//
//  Created by Alexander Milachkov on 11.03.26.
//

import SwiftUI
import WebKit

struct ContentView: View {
    var body: some View {
        EmailStylerView()
            .padding()
    }
}

struct EmailStylerView: View {
    @State private var title = ""
    @State private var fromEmail = ""
    @State private var text = ""
    @State private var theme: String = "dark"
    @State private var showResultButtons = false
    @State private var showPreview = false
    @State private var showMailComposer = false
    @State private var html = ""
    
    var body: some View {
        NavigationStack {
            ScrollView(.vertical) {
                VStack(spacing: 20) {
                    TextField("Title:", text: $title)
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled(true)
                        .textInputAutocapitalization(.sentences)
                    
                    TextField("Email From:", text: $fromEmail)
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled(true)
                        .textInputAutocapitalization(.sentences)
                    
                    TextEditor(text: $text)
                        .font(.system(.body, design: .monospaced))
                        .frame(minHeight: 200)
                        .border(Color.gray.opacity(0.3))
                    
                    Picker("Theme", selection: $theme) {
                        Text("Dark").tag("dark")
                        Text("Light").tag("light")
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    
                    VStack {
                        HStack {
                            Button("Generate") {
                                html = generateHTML(title: title, fromEmail: fromEmail, text: text, theme: theme)
                                showResultButtons = true
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.green)
                            
                            Button("Generate & Preview") {
                                html = generateHTML(title: title, fromEmail: fromEmail, text: text, theme: theme)
                                showPreview = true
                                showResultButtons = true
                            }
                            .buttonStyle(.bordered)
                            .tint(.green)
                        }
                        
                        if showResultButtons {
                            HStack {
                                Button("Copy HTML to Clipboard") {
                                    UIPasteboard.general.string = html
                                }
                                .buttonStyle(.bordered)
                                
                                Button("Send Email") {
                                    showMailComposer = true
                                }
                                .buttonStyle(.borderedProminent)
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Email Styler")
        }
        .onChange(of: title) {
            showResultButtons = false
        }
        .onChange(of: fromEmail) {
            showResultButtons = false
        }
        .onChange(of: text) {
            showResultButtons = false
        }
        .onChange(of: theme) {
            showResultButtons = false
        }
        .sheet(isPresented: $showPreview) {
            WebPreview(html: html)
        }
        .sheet(isPresented: $showMailComposer) {
            MailView(
                subject: title,
                htmlBody: html,
                toRecipients: []
            )
        }
    }
    
    private func generateHTML(title: String, fromEmail: String, text: String, theme: String) -> String {
        let titleLimit = 30
        let trimmedTitle = title.count > titleLimit
        ? String(title.prefix(titleLimit)) + "..."
        : title
        
        let escapedTitle = trimmedTitle
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
        
        let escapedFromEmail = fromEmail
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
        
        let escaped = text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "\t", with: "&nbsp;&nbsp;&nbsp;&nbsp;")
            .replacingOccurrences(of: "\n", with: "<br>")
        
        let markdownPH = markdownLinksToPlaceholders(escaped)
        let linked = linkifyPlainText(markdownPH.processed)
        let markdownLinked = restoreAnchors(linked, anchors: markdownPH.anchors)
        
        let bgGradient = theme == "dark"
        ? "linear-gradient(135deg, #0f172a 0%, #1e293b 100%)"
        : "linear-gradient(135deg, #f8fafc 0%, #e2e8f0 100%)"
        
        //        More pastel, not so bright gradient:
        //        let outerBg = theme == "dark"
        //            ? "linear-gradient(45deg, #1e1b4b 0%, #312e81 38%, #7c3aed 68%, #f59e0b 100%)"
        //            : "linear-gradient(45deg, #fef9c3 0%, #fde68a 38%, #d9f99d 68%, #86efac 100%)"
        
        let outerBg = theme == "dark"
        ? "linear-gradient(45deg, #172554 0%, #312e81 42%, #6d28d9 72%, #ea580c 100%)"
        : "linear-gradient(45deg, #fef08a 0%, #fde047 35%, #bef264 68%, #4ade80 100%)"
        
        let textColor = theme == "dark" ? "#e5e7eb" : "#0f172a"
        let panelBg = theme == "dark" ? "rgba(15, 23, 42, 0.72)" : "rgba(255, 255, 255, 0.82)"
        let mutedColor = theme == "dark" ? "#94a3b8" : "#64748b"
        let linkColor = theme == "dark" ? "#7dd3fc" : "#0284c7"
        let titleColor = theme == "dark" ? "#cbd5e1" : "#334155"
        
        return """
        <!DOCTYPE html>
        <html>
        <head>
          <meta charset="UTF-8">
          <meta name="viewport" content="width=device-width, initial-scale=1.0">
          <style>
            body {
              margin: 0;
              padding: 32px 16px;
              min-height: 100vh;
              background: \(outerBg);
              background-repeat: no-repeat;
              background-attachment: fixed;
              background-size: cover;
              font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            }
            .canvas {
              width: 100%;
              max-width: 600px;
              margin: 0 auto;
              background: \(bgGradient);
              border-radius: 18px;
              box-shadow: 0 20px 60px rgba(0,0,0,0.28);
              overflow: hidden;
            }
            .chrome {
              padding: 14px 18px 0 18px;
            }
            .topbar {
              display: flex;
              align-items: center;
              justify-content: space-between;
              gap: 12px;
            }
            .dots {
              display: flex;
              align-items: center;
              min-width: 70px;
              flex: 0 0 70px;
            }
            .dot {
              display: inline-block;
              width: 10px;
              height: 10px;
              border-radius: 50%;
              margin-right: 8px;
            }
            .dot.red { background: #ff5f57; }
            .dot.yellow { background: #febc2e; }
            .dot.green { background: #28c840; }
        
            .title {
              flex: 1;
              text-align: center;
              color: \(titleColor);
              font-size: 14px;
              font-weight: 600;
              line-height: 1.2;
              padding-right: 70px;
              white-space: nowrap;
              overflow: hidden;
              text-overflow: ellipsis;
            }
        
            .content-wrap {
              padding: 18px;
            }
            .content {
              background: \(panelBg);
              border-radius: 12px;
              padding: 22px 24px;
              color: \(textColor);
              font-family: SFMono-Regular, Menlo, Monaco, Consolas, 'Liberation Mono', 'Courier New', monospace;
              font-size: 15px;
              line-height: 1.7;
              white-space: pre-wrap;
              word-break: break-word;
              box-shadow: inset 0 1px 0 rgba(255,255,255,0.06);
              text-align: left;
            }
            .content a {
              color: \(linkColor);
              text-decoration: underline;
            }
            .footer {
              padding: 0 18px 18px 18px;
              color: \(mutedColor);
              font-size: 12px;
              text-align: right;
            }
          </style>
        </head>
        <body>
          <div class="canvas">
            <div class="chrome">
              <div class="topbar">
                <div class="dots">
                  <span class="dot red"></span>
                  <span class="dot yellow"></span>
                  <span class="dot green"></span>
                </div>
                <div class="title">\(escapedTitle)</div>
              </div>
            </div>
        
            <div class="content-wrap">
              <div class="content">\(markdownLinked)</div>
            </div>
        
            <div class="footer">Sent by: \(escapedFromEmail)</div>
          </div>
        </body>
        </html>
        """
    }

    private func markdownLinksToPlaceholders(_ text: String) -> (processed: String, anchors: [String]) {
        let pattern = #"\[([^\]]+)\]\(([^)]+)\)"#

        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return (text, [])
        }

        var result = text
        var anchors: [String] = []

        let matches = regex.matches(in: text, range: NSRange(text.startIndex..., in: text))

        for match in matches.reversed() {
            guard
                match.numberOfRanges == 3,
                let fullRange = Range(match.range(at: 0), in: result),
                let labelRange = Range(match.range(at: 1), in: result),
                let urlRange = Range(match.range(at: 2), in: result)
            else { continue }

            let label = String(result[labelRange])
            let url = String(result[urlRange])

            let anchor = #"<a href="\#(url)">\#(label)</a>"#
            let token = "___ANCHOR_\(anchors.count)___"

            anchors.append(anchor)
            result.replaceSubrange(fullRange, with: token)
        }

        return (result, anchors)
    }

    private func linkifyPlainText(_ text: String) -> String {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else {
            return text
        }

        var result = text
        let matches = detector.matches(in: text, options: [], range: NSRange(text.startIndex..., in: text))

        for match in matches.reversed() {
            guard
                let range = Range(match.range, in: result),
                let url = match.url?.absoluteString
            else { continue }

            let visibleText = String(result[range])
            let replacement = #"<a href="\#(url)">\#(visibleText)</a>"#
            result.replaceSubrange(range, with: replacement)
        }

        return result
    }

    private func restoreAnchors(_ text: String, anchors: [String]) -> String {
        var result = text

        for (index, anchor) in anchors.enumerated() {
            let token = "___ANCHOR_\(index)___"
            result = result.replacingOccurrences(of: token, with: anchor)
        }

        return result
    }

}

struct WebPreview: UIViewRepresentable {
    let html: String
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.loadHTMLString(html, baseURL: nil)
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}


#Preview {
    ContentView()
}
