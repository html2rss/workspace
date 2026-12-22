# WHATWG conformance

html2rss reads pages the way a browser does, following the WHATWG URL, MIME Sniffing, Encoding and HTML standards. It moves forward without compatibility layers. Work items live in the tranche [html2rss/workspace#24](https://github.com/html2rss/workspace/issues/24); this file records the decisions and the options rejected.

## Decisions

- **Done:** core passes vendored web-platform-tests (WPT) data for URL, MIME sniffing, encoding and HTML parsing. Scrape-quality baselines are re-recorded when they move; they don't block.
- **Release:** one core release with no major bump, then one web gem bump.
- **Order:** URL first (WPT fixture, `Location` through `Html2rss::Url`, IDN fix in the web URL field). Then MIME sniffing, the HTML5 parser, meta refresh and `<time datetime>`.
- **URL engine:** `uri-whatwg_parser` replaces Addressable inside `Html2rss::Url` (974 of 987 WPT cases; Addressable passed 607). Loading the gem replaces stdlib's URI parser for the whole process, which breaks other libraries (HTTPX parses `Alt-Svc: h3=":443"` with `URI.parse`). Core therefore restores stdlib's global parser right after loading the gem and uses the WHATWG parser only in `Html2rss::Url` (decided 2026-12-22). The guard goes once upstream offers a non-global mode; the fix is proposed upstream.
- **HTML parser:** `Nokogiri::HTML5` at every call site, fragments included. Workarounds for the HTML4 parser are deleted. The HTML Standard's tree is the fidelity reference; work on faster engines restarts afterwards, measured against that tree.
- **Signed feed tokens:** `CustomizeSchema::VERSION` becomes 2. Version-1 tokens that carry selectors are rejected with a "recreate this feed" error, because the HTML5 parser can change what selectors match. Version-1 tokens without selectors keep working. This is a one-release exception to the stable-token rule in `AGENTS.md`.
- **Configs:** run the fetch tests the same day on the old and the new parser, and fix only the configs whose results differ, in the same release.
- **Meta refresh:** followed only when the page yields no articles and the target is http(s). Each hop counts against `max_redirects`.
- **`<time datetime>`:** the attribute is parsed strictly against the HTML date microsyntaxes. If it is invalid, the element's visible text is parsed leniently. The attribute is never parsed leniently. This holds everywhere, including config selectors that read a `<time>` element's `datetime` attribute.
- **MIME:** follow the spec exactly, sniffing the body only when the header is missing or generic. A mislabeled response fails with a clear error. There is no config override. JSON is decided by the header alone, because the standard has no JSON sniffing rule. `application/xhtml+xml` is read as HTML.

## Rejected

- **Keep the gem as the process-wide URI parser:** it changes `URI.parse` for every library in the process and broke HTTPX on CDN responses.
- **Keep the libxml2 tree as the fidelity reference (#501):** it measured the HTML Standard engines (lexbor, html5ever) against libxml2's non-standard tree.
- **Own URL parser:** a maintained WHATWG parser gem exists; fix gaps upstream instead.
- **Keep Addressable:** RFC 3986 plus hand patches never converges on the WHATWG standard.
- **Reject all version-1 tokens:** tokens without selectors keep their meaning.
- **Fix every config failing on the new parser:** without the same-day comparison, the failures mix in changes the sites made themselves.
- **Always follow meta refresh, or follow below a delay threshold:** pages that refresh themselves would never be scraped.
- **Let the body override the header:** core would be guessing against the spec.
- **Response-type config key:** no config needs one; add it only when one does.
- **Lenient parsing of `datetime` attributes:** it turns invalid values into wrong dates.
