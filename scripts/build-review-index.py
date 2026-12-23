#!/usr/bin/env python3
"""Inject the MUnit-report navigation into a published review landing page.

The committed base page (reports/index.html, produced by /mule-ecommerce-review-app)
carries two markers:  <!-- MUNIT_NAV -->  (top-bar pills)  and  <!-- MUNIT_CARDS -->
(the reports grid). This script fills them in from the sibling *.html coverage reports
that are present in the given directory, so the navigation always reflects the actual
reports published in that run — nothing about the report set is hardcoded in the page.

Usage:  python3 scripts/build-review-index.py <dir>
        (<dir> holds index.html plus the coverage reports; index.html is rewritten in place.)
"""
import sys
import os
import glob
import html


def label(name):
    if name == "summary.html":
        return "Coverage summary"
    if name.endswith("-report.html"):
        return name[: -len("-report.html")] + ".xml"
    return name


def describe(name):
    if name == "summary.html":
        return ("Overall application coverage across all Mule configuration files "
                "— the MUnit report entry point.")
    if name.endswith("-report.html"):
        return "MUnit coverage for " + name[: -len("-report.html")] + ".xml."
    return "MUnit coverage report."


def main(d):
    base_path = os.path.join(d, "index.html")
    if not os.path.isfile(base_path):
        print("::warning::%s has no index.html base page — skipping nav injection." % d)
        return 0

    with open(base_path, encoding="utf-8") as fh:
        base = fh.read()

    names = [os.path.basename(p) for p in glob.glob(os.path.join(d, "*.html"))
             if os.path.basename(p) != "index.html"]
    # Summary first, then the rest alphabetically.
    names.sort(key=lambda n: (0 if n == "summary.html" else 1, n))

    nav, cards = [], []
    if not names:
        nav.append('<span class="empty">No coverage reports in this run.</span>')
        cards.append('<p class="empty">No MUnit coverage reports were published with this PR.</p>')
    for n in names:
        en = html.escape(n)
        lab = label(n)
        el = html.escape(lab)
        ed = html.escape(describe(n))
        ic = html.escape(lab[0].upper()) if lab else "?"
        feat = (n == "summary.html")
        nav_cls = ' class="primary"' if feat else ''
        card_cls = ' feat' if feat else ''
        nav.append('<a href="%s"%s>%s</a>' % (en, nav_cls, el))
        cards.append(
            '<a class="rcard-link" href="%s"><div class="rcard%s">'
            '<div class="ico">%s</div><h3>%s</h3><p>%s</p>'
            '<span class="open">Open report \u2192</span></div></a>'
            % (en, card_cls, ic, el, ed)
        )

    out = base.replace("<!-- MUNIT_NAV -->", "\n      ".join(nav))
    out = out.replace("<!-- MUNIT_CARDS -->", "\n      ".join(cards))

    with open(base_path, "w", encoding="utf-8") as fh:
        fh.write(out)
    print("Injected %d report link(s) into %s" % (len(names), base_path))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "."))
