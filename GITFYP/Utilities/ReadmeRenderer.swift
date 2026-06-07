//
//  ReadmeRenderer.swift
//  GITFYP
//

import Foundation

enum ReadmeRenderer {
    static func firstDisplayImageURL(in markdown: String, repository: GitHubRepository) -> URL? {
        let imageURLs = imageReferences(in: markdown)
            .compactMap { resolveURL($0.url, repository: repository, forImage: true).map { ($0, $0.absoluteString.lowercased(), $0) } }

        return imageURLs
            .first { imageURL in
                let lowercasedURL = imageURL.1
                return !lowercasedURL.contains("shields.io")
                    && !lowercasedURL.contains("badgen.net")
                    && !lowercasedURL.contains("badge")
            }?
            .2
        ?? imageURLs.first?.2
    }

    static func htmlDocument(
        renderedHTML: String,
        markdown: String,
        repository: GitHubRepository
    ) -> String {
        let content = renderedHTML.isEmpty
            ? fallbackHTMLBody(from: markdown, repository: repository)
            : rewriteRelativeURLs(in: renderedHTML, repository: repository)

        return """
        <!doctype html>
        <html>
        <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
        <style>
        \(githubDarkCSS)
        </style>
        </head>
        <body>
        <main class="markdown-body">
        \(content)
        </main>
        </body>
        </html>
        """
    }

    static func fallbackHTMLDocument(markdown: String, repository: GitHubRepository) -> String {
        htmlDocument(renderedHTML: "", markdown: markdown, repository: repository)
    }

    static func baseURL(for repository: GitHubRepository) -> URL? {
        let branch = repository.defaultBranch ?? "main"
        return URL(string: "https://raw.githubusercontent.com/\(repository.ownerName)/\(repository.repoName)/\(branch)/")
    }

    private static func imageReferences(in markdown: String) -> [ImageReference] {
        var references: [ImageReference] = []

        if let markdownRegex = try? NSRegularExpression(pattern: "!\\[([^\\]]*)\\]\\(([^\\)]+)\\)") {
            let source = markdown as NSString
            let matches = markdownRegex.matches(in: markdown, range: NSRange(location: 0, length: source.length))
            references.append(contentsOf: matches.map {
                ImageReference(
                    altText: source.substring(with: $0.range(at: 1)),
                    url: source.substring(with: $0.range(at: 2))
                )
            })
        }

        if let htmlRegex = try? NSRegularExpression(pattern: #"<img[^>]+src=["']([^"']+)["'][^>]*>"#, options: [.caseInsensitive]) {
            let source = markdown as NSString
            let matches = htmlRegex.matches(in: markdown, range: NSRange(location: 0, length: source.length))
            references.append(contentsOf: matches.map {
                ImageReference(altText: "", url: source.substring(with: $0.range(at: 1)))
            })
        }

        return references
    }

    private static func rewriteRelativeURLs(in html: String, repository: GitHubRepository) -> String {
        let rewrittenImages = rewriteAttribute("src", in: html, repository: repository, forImage: true)
        return rewriteAttribute("href", in: rewrittenImages, repository: repository, forImage: false)
    }

    private static func rewriteAttribute(
        _ attribute: String,
        in html: String,
        repository: GitHubRepository,
        forImage: Bool
    ) -> String {
        guard let regex = try? NSRegularExpression(
            pattern: #"\#(attribute)=["']([^"']+)["']"#,
            options: [.caseInsensitive]
        ) else {
            return html
        }

        let source = html as NSString
        let matches = regex.matches(in: html, range: NSRange(location: 0, length: source.length)).reversed()
        var output = html

        for match in matches {
            let value = source.substring(with: match.range(at: 1))
            guard let resolved = resolveURL(value, repository: repository, forImage: forImage) else {
                continue
            }

            let replacement = "\(attribute)=\"\(resolved.absoluteString)\""
            if let range = Range(match.range, in: output) {
                output.replaceSubrange(range, with: replacement)
            }
        }

        return output
    }

    static func resolveURL(_ rawValue: String, repository: GitHubRepository, forImage: Bool) -> URL? {
        var value = rawValue
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))

        if let firstToken = value.split(separator: " ").first {
            value = String(firstToken)
        }

        guard !value.isEmpty, !value.hasPrefix("#"), !value.hasPrefix("data:") else {
            return nil
        }

        if value.hasPrefix("//") {
            return URL(string: "https:\(value)")
        }

        if value.hasPrefix("http://") || value.hasPrefix("https://") {
            return normalizeGitHubBlobURL(value, forImage: forImage) ?? URL(string: value)
        }

        let branch = repository.defaultBranch ?? "main"
        var path = value
        if path.hasPrefix("/") {
            path.removeFirst()
        }
        if path.hasPrefix("./") {
            path.removeFirst(2)
        }

        let escapedPath = path.replacingOccurrences(of: " ", with: "%20")
        if forImage {
            return URL(string: "https://raw.githubusercontent.com/\(repository.ownerName)/\(repository.repoName)/\(branch)/\(escapedPath)")
        }

        return URL(string: "https://github.com/\(repository.ownerName)/\(repository.repoName)/blob/\(branch)/\(escapedPath)")
    }

    private static func normalizeGitHubBlobURL(_ value: String, forImage: Bool) -> URL? {
        guard forImage,
              let url = URL(string: value),
              url.host == "github.com" else {
            return nil
        }

        let components = url.pathComponents
        guard components.count > 5, components[3] == "blob" else {
            return nil
        }

        let owner = components[1]
        let repo = components[2]
        let branch = components[4]
        let path = components.dropFirst(5).joined(separator: "/")
        return URL(string: "https://raw.githubusercontent.com/\(owner)/\(repo)/\(branch)/\(path)")
    }

    private static func fallbackHTMLBody(from markdown: String, repository: GitHubRepository) -> String {
        var html: [String] = []
        var paragraph: [String] = []
        var listItems: [String] = []
        var codeLines: [String] = []
        var isInCodeBlock = false

        func flushParagraph() {
            guard !paragraph.isEmpty else { return }
            html.append("<p>\(inlineHTML(paragraph.joined(separator: " "), repository: repository))</p>")
            paragraph.removeAll()
        }

        func flushList() {
            guard !listItems.isEmpty else { return }
            html.append("<ul>\(listItems.joined())</ul>")
            listItems.removeAll()
        }

        for rawLine in markdown.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespaces)

            if line.hasPrefix("```") {
                if isInCodeBlock {
                    html.append("<pre><code>\(escapeHTML(codeLines.joined(separator: "\n")))</code></pre>")
                    codeLines.removeAll()
                    isInCodeBlock = false
                } else {
                    flushParagraph()
                    flushList()
                    isInCodeBlock = true
                }
                continue
            }

            if isInCodeBlock {
                codeLines.append(rawLine)
                continue
            }

            if line.isEmpty {
                flushParagraph()
                flushList()
            } else if line.hasPrefix("#") {
                flushParagraph()
                flushList()
                let level = min(line.prefix { $0 == "#" }.count, 6)
                let title = line.dropFirst(level).trimmingCharacters(in: .whitespaces)
                html.append("<h\(level)>\(inlineHTML(String(title), repository: repository))</h\(level)>")
            } else if line.hasPrefix("- ") || line.hasPrefix("* ") {
                flushParagraph()
                listItems.append("<li>\(inlineHTML(String(line.dropFirst(2)), repository: repository))</li>")
            } else if line.hasPrefix("> ") {
                flushParagraph()
                flushList()
                html.append("<blockquote>\(inlineHTML(String(line.dropFirst(2)), repository: repository))</blockquote>")
            } else if line.hasPrefix("<") {
                flushParagraph()
                flushList()
                html.append(rewriteRelativeURLs(in: rawLine, repository: repository))
            } else {
                paragraph.append(rawLine)
            }
        }

        flushParagraph()
        flushList()

        if isInCodeBlock {
            html.append("<pre><code>\(escapeHTML(codeLines.joined(separator: "\n")))</code></pre>")
        }

        return html.joined(separator: "\n")
    }

    private static func inlineHTML(_ text: String, repository: GitHubRepository) -> String {
        var output = escapeHTML(text)
        output = replaceImages(in: output, repository: repository)
        output = replaceLinks(in: output, repository: repository)
        output = replaceInlineCode(in: output)
        output = output.replacingOccurrences(
            of: #"\*\*([^*]+)\*\*"#,
            with: #"<strong>$1</strong>"#,
            options: .regularExpression
        )
        return output
    }

    private static func replaceImages(in text: String, repository: GitHubRepository) -> String {
        replaceMarkdownPattern(#"!\[([^\]]*)\]\(([^)]+)\)"#, in: text) { match in
            guard let url = resolveURL(match[2], repository: repository, forImage: true) else {
                return ""
            }
            return #"<img src="\#(url.absoluteString)" alt="\#(match[1])">"#
        }
    }

    private static func replaceLinks(in text: String, repository: GitHubRepository) -> String {
        replaceMarkdownPattern(#"\[([^\]]+)\]\(([^)]+)\)"#, in: text) { match in
            guard let url = resolveURL(match[2], repository: repository, forImage: false) else {
                return match[1]
            }
            return #"<a href="\#(url.absoluteString)">\#(match[1])</a>"#
        }
    }

    private static func replaceInlineCode(in text: String) -> String {
        replaceMarkdownPattern(#"`([^`]+)`"#, in: text) { match in
            "<code>\(match[1])</code>"
        }
    }

    private static func replaceMarkdownPattern(
        _ pattern: String,
        in text: String,
        replacement: ([String]) -> String
    ) -> String {
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return text
        }

        let source = text as NSString
        let matches = regex.matches(in: text, range: NSRange(location: 0, length: source.length)).reversed()
        var output = text

        for match in matches {
            var captures: [String] = []
            for index in 0..<match.numberOfRanges {
                captures.append(source.substring(with: match.range(at: index)))
            }
            if let range = Range(match.range, in: output) {
                output.replaceSubrange(range, with: replacement(captures))
            }
        }

        return output
    }

    private static func escapeHTML(_ text: String) -> String {
        text
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
    }

    private static let githubDarkCSS = """
    :root {
      color-scheme: dark;
      --bg: #161b22;
      --text: #c9d1d9;
      --muted: #8b949e;
      --border: #30363d;
      --blue: #2f81f7;
      --code: #0d1117;
    }
    * { box-sizing: border-box; }
    html, body {
      margin: 0;
      padding: 0;
      background: var(--bg);
      color: var(--text);
      font-family: -apple-system, BlinkMacSystemFont, "SF Pro Text", "Segoe UI", sans-serif;
      -webkit-text-size-adjust: 100%;
      overflow-wrap: break-word;
      word-break: normal;
    }
    body { padding: 6px 0 0; }
    .markdown-body {
      font-family: -apple-system, BlinkMacSystemFont, "SF Pro Text", "Segoe UI", sans-serif;
      font-size: 14px;
      line-height: 1.5;
      color: var(--text);
    }
    .markdown-body > *:first-child { margin-top: 0; }
    .markdown-body > *:last-child { margin-bottom: 0; }
    h1, h2, h3, h4, h5, h6 {
      margin: 20px 0 10px;
      font-weight: 650;
      line-height: 1.25;
      color: #f0f6fc;
    }
    h1, h2 { padding-bottom: 7px; border-bottom: 1px solid var(--border); }
    h1 { font-size: 1.42em; }
    h2 { font-size: 1.24em; }
    h3 { font-size: 1.08em; }
    h4, h5, h6 { font-size: 1em; }
    p, ul, ol, blockquote, table, pre { margin: 0 0 13px; }
    a {
      color: var(--blue);
      text-decoration: none;
      font-size: .95em;
      overflow-wrap: break-word;
    }
    img {
      max-width: 100%;
      max-height: 320px;
      width: auto;
      height: auto;
      object-fit: contain;
      display: block;
      margin: 10px auto;
      border-radius: 8px;
      border: 1px solid var(--border);
      background: #0d1117;
    }
    a > img,
    img[src*="shields.io"],
    img[src*="badgen.net"],
    img[src*="badge"],
    img[src*="codecov"],
    img[src*="github.com/actions"] {
      display: inline-block;
      max-width: 100%;
      max-height: 24px;
      width: auto;
      margin: 3px 4px 3px 0;
      vertical-align: middle;
      border: 0;
      border-radius: 5px;
      background: transparent;
    }
    code {
      font-family: ui-monospace, SFMono-Regular, SF Mono, Menlo, Consolas, monospace;
      font-size: 85%;
      padding: .2em .4em;
      border-radius: 6px;
      background: rgba(110,118,129,.28);
    }
    pre {
      padding: 14px;
      overflow-x: auto;
      border-radius: 8px;
      background: var(--code);
      border: 1px solid var(--border);
      -webkit-overflow-scrolling: touch;
    }
    pre code {
      padding: 0;
      background: transparent;
      white-space: pre;
    }
    blockquote {
      padding: 0 1em;
      color: var(--muted);
      border-left: .25em solid var(--border);
    }
    table {
      display: block;
      width: max-content;
      min-width: 100%;
      max-width: 100%;
      overflow-x: auto;
      -webkit-overflow-scrolling: touch;
      border-spacing: 0;
      border-collapse: collapse;
      white-space: normal;
    }
    th, td {
      min-width: 132px;
      max-width: 280px;
      padding: 8px 10px;
      border: 1px solid var(--border);
      vertical-align: top;
      font-size: 13px;
      line-height: 1.45;
      white-space: normal;
      word-break: normal;
      overflow-wrap: break-word;
    }
    th {
      font-weight: 650;
      color: #f0f6fc;
      background: #161b22;
    }
    tr:nth-child(2n) { background: #0d1117; }
    hr {
      height: 1px;
      padding: 0;
      margin: 24px 0;
      background: var(--border);
      border: 0;
    }
    kbd {
      display: inline-block;
      padding: 3px 5px;
      font: 11px ui-monospace, SFMono-Regular, SF Mono, Menlo, Consolas, monospace;
      color: var(--text);
      vertical-align: middle;
      background: #161b22;
      border: solid 1px var(--border);
      border-bottom-color: #6e7681;
      border-radius: 6px;
      box-shadow: inset 0 -1px 0 #6e7681;
    }
    """
}

private struct ImageReference {
    let altText: String
    let url: String
}
