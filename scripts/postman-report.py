#!/usr/bin/env python3
"""Build a self-contained HTML report from a Postman CLI JSON run export (newman-format).

Usage:
  postman-report.py --input run.json --output report.html \
    --app customer-salesforce-api --env Sandbox --folder "CUSTOMER SALESFORCE API" \
    --run-url https://github.com/... --result 0

Design notes:
- The report is BEST-EFFORT: if run.json is missing or unparseable, it still emits a minimal page
  stating the overall pass/fail (from --result) and pointing at the Actions log. The quality gate is
  the workflow's exit code, never this report.
- NO secrets / PII: request headers and bodies carry client_id/client_secret, so they are NEVER
  rendered. Only item name, method, request path, response status/time, and assertion names/messages
  appear. URLs are reduced to their path.
- Self-contained: one file, all CSS inline, no network/CDN. Palette matches the app-review report.
"""
import argparse
import datetime
import html
import json
import sys

# Palette (shared with the app-review HTML report).
CSS = """
  :root{font-family:-apple-system,"Segoe UI",Roboto,sans-serif;}
  body{max-width:960px;margin:2rem auto;padding:0 1rem;color:#1d2939;line-height:1.5}
  h1 small{color:#667085;font-weight:500}
  .meta{color:#475467;font-size:.9rem}
  .cards{display:flex;gap:.75rem;flex-wrap:wrap;margin:1rem 0}
  .card{border-radius:8px;padding:.75rem 1rem;font-weight:600}
  .pass{color:#067647;background:#ecfdf3}.fail{color:#b42318;background:#fef3f2}
  .skip{color:#475467;background:#f2f4f7}.neutral{color:#344054;background:#f8f9fc}
  table{border-collapse:collapse;width:100%;margin:.5rem 0 2rem}
  th,td{text-align:left;padding:.5rem .6rem;border-bottom:1px solid #eaecf0;vertical-align:top}
  th{font-size:.8rem;text-transform:uppercase;letter-spacing:.03em;color:#667085}
  code{background:#f2f4f7;padding:.1rem .3rem;border-radius:4px;font-size:.85em}
  .st-ok{color:#067647;font-weight:600}.st-bad{color:#b42318;font-weight:600}
  .err{color:#b42318}
  .banner{border-radius:8px;padding:.6rem 1rem;font-weight:600;margin:1rem 0}
  .banner.ok{color:#067647;background:#ecfdf3}.banner.bad{color:#b42318;background:#fef3f2}
  footer{color:#667085;font-size:.85rem;margin-top:2rem;border-top:1px solid #eaecf0;padding-top:1rem}
"""


def esc(v):
    return html.escape(str(v if v is not None else ""))


def url_path(url):
    """Reduce a newman URL (object or string) to its path+query, dropping scheme/host/secrets."""
    if isinstance(url, str):
        # Strip scheme://host, keep from the first path slash.
        s = url
        if "://" in s:
            s = s.split("://", 1)[1]
            s = "/" + s.split("/", 1)[1] if "/" in s else "/"
        return s
    if isinstance(url, dict):
        path = url.get("path") or []
        if isinstance(path, list):
            p = "/" + "/".join(str(seg) for seg in path)
        else:
            p = "/" + str(path)
        q = url.get("query") or []
        pairs = []
        if isinstance(q, list):
            for item in q:
                if isinstance(item, dict) and not item.get("disabled"):
                    pairs.append(f"{item.get('key','')}={item.get('value','')}")
        if pairs:
            p += "?" + "&".join(pairs)
        return p
    return ""


def parse_run(data):
    """Extract summary + per-request rows + failures from a newman-format run export."""
    run = data.get("run", data) if isinstance(data, dict) else {}
    stats = run.get("stats", {}) or {}

    def stat(group):
        g = stats.get(group, {}) or {}
        total = int(g.get("total", 0) or 0)
        failed = int(g.get("failed", 0) or 0)
        pending = int(g.get("pending", 0) or 0)
        return total, failed, pending

    req_total, req_failed, req_pending = stat("requests")
    asrt_total, asrt_failed, asrt_pending = stat("assertions")

    executions = run.get("executions", []) or []
    rows = []
    for ex in executions:
        item = ex.get("item", {}) or {}
        request = ex.get("request", {}) or {}
        response = ex.get("response", {}) or {}
        asserts = ex.get("assertions", []) or []
        a_total = len(asserts)
        a_failed = sum(1 for a in asserts if a.get("error"))
        rows.append({
            "name": item.get("name", "(unnamed)"),
            "method": request.get("method", ""),
            "path": url_path(request.get("url")),
            "code": response.get("code", ""),
            "status": response.get("status", ""),
            "time": response.get("responseTime", ""),
            "a_total": a_total,
            "a_failed": a_failed,
        })

    # Fallbacks when stats are absent but executions are present.
    if req_total == 0 and rows:
        req_total = len(rows)
        req_failed = sum(1 for r in rows if r["a_failed"] > 0)
    if asrt_total == 0 and rows:
        asrt_total = sum(r["a_total"] for r in rows)
        asrt_failed = sum(r["a_failed"] for r in rows)

    failures = []
    for f in run.get("failures", []) or []:
        err = f.get("error", {}) or {}
        src = f.get("source", {}) or {}
        failures.append({
            "name": src.get("name", "(unknown request)"),
            "assertion": err.get("test") or err.get("name", ""),
            "message": err.get("message", ""),
        })

    timings = run.get("timings", {}) or {}
    duration_ms = None
    try:
        duration_ms = int(timings.get("completed", 0)) - int(timings.get("started", 0))
    except (TypeError, ValueError):
        duration_ms = None

    return {
        "req_total": req_total, "req_failed": req_failed, "req_pending": req_pending,
        "asrt_total": asrt_total, "asrt_failed": asrt_failed, "asrt_pending": asrt_pending,
        "rows": rows, "failures": failures, "duration_ms": duration_ms,
    }


def render(summary, meta):
    ts = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    overall_ok = meta["result"] == "0"
    parts = []
    parts.append("<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\">")
    parts.append(f"<title>{esc(meta['app'])} — functional tests {ts}</title>")
    parts.append(f"<style>{CSS}</style></head><body>")
    parts.append(f"<h1>{esc(meta['app'])} <small>— functional tests · {esc(meta['env'])}</small></h1>")
    parts.append(
        "<p class=\"meta\">Folder <code>{folder}</code> · {ts} · "
        "<a href=\"{run}\">GitHub Actions run</a></p>".format(
            folder=esc(meta["folder"]), ts=ts, run=esc(meta["run_url"]))
    )

    banner_cls = "ok" if overall_ok else "bad"
    banner_txt = "PASSED — all functional checks green" if overall_ok \
        else "FAILED — functional checks did not pass (quality gate tripped)"
    parts.append(f"<div class=\"banner {banner_cls}\">{esc(banner_txt)}</div>")

    if summary is None:
        parts.append(
            "<p class=\"err\">No machine-readable run output (run.json) was produced — "
            "see the GitHub Actions log for the Postman CLI output.</p>")
    else:
        req_pass = summary["req_total"] - summary["req_failed"] - summary["req_pending"]
        asrt_pass = summary["asrt_total"] - summary["asrt_failed"] - summary["asrt_pending"]
        dur = "—"
        if summary["duration_ms"] is not None and summary["duration_ms"] >= 0:
            dur = f"{summary['duration_ms'] / 1000:.1f}s"
        parts.append("<div class=\"cards\">")
        parts.append(f"<span class=\"card neutral\">Requests {summary['req_total']}</span>")
        parts.append(f"<span class=\"card pass\">Req passed {req_pass}</span>")
        parts.append(f"<span class=\"card {'fail' if summary['req_failed'] else 'skip'}\">Req failed {summary['req_failed']}</span>")
        parts.append(f"<span class=\"card pass\">Assertions passed {asrt_pass}</span>")
        parts.append(f"<span class=\"card {'fail' if summary['asrt_failed'] else 'skip'}\">Assertions failed {summary['asrt_failed']}</span>")
        parts.append(f"<span class=\"card neutral\">Duration {dur}</span>")
        parts.append("</div>")

        # Per-request table.
        parts.append("<h2>Requests</h2>")
        parts.append("<table><thead><tr><th>Request</th><th>Method</th><th>Path</th>"
                     "<th>HTTP</th><th>Assertions</th><th>Time</th></tr></thead><tbody>")
        for r in summary["rows"]:
            a_cls = "st-bad" if r["a_failed"] else "st-ok"
            a_txt = f"{r['a_total'] - r['a_failed']}/{r['a_total']} passed"
            http = f"{esc(r['code'])} {esc(r['status'])}".strip()
            time_txt = f"{esc(r['time'])} ms" if r["time"] != "" else "—"
            parts.append(
                f"<tr><td>{esc(r['name'])}</td><td><code>{esc(r['method'])}</code></td>"
                f"<td><code>{esc(r['path'])}</code></td><td>{http}</td>"
                f"<td class=\"{a_cls}\">{esc(a_txt)}</td><td>{time_txt}</td></tr>")
        parts.append("</tbody></table>")

        # Failures detail.
        if summary["failures"]:
            parts.append("<h2>Failures</h2>")
            parts.append("<table><thead><tr><th>Request</th><th>Assertion</th><th>Detail</th></tr></thead><tbody>")
            for f in summary["failures"]:
                parts.append(
                    f"<tr><td>{esc(f['name'])}</td><td>{esc(f['assertion'])}</td>"
                    f"<td class=\"err\">{esc(f['message'])}</td></tr>")
            parts.append("</tbody></table>")

    parts.append("<footer>mule-ecommerce app kit · functional test report · "
                 "best-effort presentation of the Postman run (the gate is the workflow exit code). "
                 "No secrets or request headers/bodies are included.</footer>")
    parts.append("</body></html>")
    return "".join(parts)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--input", required=True)
    ap.add_argument("--output", required=True)
    ap.add_argument("--app", default="")
    ap.add_argument("--env", default="")
    ap.add_argument("--folder", default="")
    ap.add_argument("--run-url", default="")
    ap.add_argument("--result", default="1")
    args = ap.parse_args()

    summary = None
    try:
        with open(args.input, "r", encoding="utf-8") as fh:
            data = json.load(fh)
        summary = parse_run(data)
    except (OSError, ValueError) as e:
        print(f"::warning::Could not parse {args.input}: {e} — emitting minimal report.", file=sys.stderr)

    meta = {
        "app": args.app, "env": args.env, "folder": args.folder,
        "run_url": args.run_url, "result": str(args.result),
    }
    out = render(summary, meta)
    with open(args.output, "w", encoding="utf-8") as fh:
        fh.write(out)
    print(f"Wrote {args.output} ({len(out)} bytes)")


if __name__ == "__main__":
    main()
