"""Builds the three Riskfolio design canvases (wireframes, mockups, prototype)
from one description of the app's screens, so all three stay in step with
each other and with the app (lib/app_theme.dart, lib/views/*)."""
import json, math, os, sys
from datetime import datetime, timezone

# ---------------------------------------------------------------- themes
MOCK = dict(
    name="mock", bg="#0F172A", card="#1E293B", text="#F8FAFC", muted="#94A3B8",
    accent="#F59E0B", on_accent="#0F172A", accent_soft="rgba(245,158,11,0.18)",
    border="#334155", profit="#10B981", loss="#F87171", warn="#F59E0B",
    chart=["#F59E0B", "#22D3EE", "#3B82F6", "#A78BFA", "#F472B6", "#64748B"],
    card_border="none", icon="#F8FAFC", links=False, scroll=False,
)
WIRE = dict(
    name="wire", bg="#FFFFFF", card="#F1F1F1", text="#1F1F1F", muted="#5C5C5C",
    accent="#3A3A3A", on_accent="#FFFFFF", accent_soft="#DADADA",
    border="#BDBDBD", profit="#1F1F1F", loss="#1F1F1F", warn="#1F1F1F",
    chart=["#3A3A3A", "#666666", "#8C8C8C", "#ABABAB", "#C6C6C6", "#DDDDDD"],
    card_border="1px solid #CFCFCF", icon="#3A3A3A", links=False, scroll=False,
)
PROTO = dict(MOCK, name="proto", links=True, scroll=True)

FONT = ('<link rel="preconnect" href="https://fonts.googleapis.com">'
        '<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&amp;display=swap" rel="stylesheet">')

# ---------------------------------------------------------------- icons (24px stroke)
ICONS = {
    "home": '<path d="M3 10.5 12 3l9 7.5V21h-6v-6H9v6H3z"/>',
    "add": '<circle cx="12" cy="12" r="9"/><path d="M12 8v8M8 12h8"/>',
    "person": '<circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 4-6 8-6s8 2 8 6"/>',
    "search": '<circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/>',
    "shield": '<path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/>',
    "bulb": '<path d="M9 18h6M10 21h4M12 3a6 6 0 0 0-3.5 10.9c.6.5 1 1.2 1 2.1h5c0-.9.4-1.6 1-2.1A6 6 0 0 0 12 3z"/>',
    "warn": '<path d="M12 3 2 20h20zM12 9v5M12 17h.01"/>',
    "chevron": '<path d="M9 6l6 6-6 6"/>',
    "back": '<path d="M19 12H5M11 6l-6 6 6 6"/>',
    "gear": '<circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M4.9 4.9 7 7M17 17l2.1 2.1M4.9 19.1 7 17M17 7l2.1-2.1"/>',
    "chart": '<path d="M3 17l6-6 4 4 8-9"/>',
    "eye": '<path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>',
    "login": '<path d="M10 17l5-5-5-5M15 12H3M14 3h6v18h-6"/>',
    "up": '<path d="M12 19V5M6 11l6-6 6 6"/>',
    "check": '<circle cx="12" cy="12" r="9"/><path d="M8 12l3 3 5-6"/>',
    "info": '<circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/>',
}

def icon(name, size, color, label=None):
    aria = f'role="img" aria-label="{label}"' if label else 'aria-hidden="true"'
    return (f'<svg {aria} width="{size}" height="{size}" viewBox="0 0 24 24" fill="none" '
            f'stroke="{color}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" '
            f'style="flex: none">{ICONS[name]}</svg>')

# ---------------------------------------------------------------- data
USDTRY = 42.36
ASSETS = [  # name, subtitle, currency, value (own currency), cost (own currency)
    ("THYAO", "50 shares · BIST", "TRY", 50 * 305.0, 50 * 280.0),
    ("Gram Gold", "20 g · Gold", "TRY", 20 * 5842.0, 20 * 3500.0),
    ("AAPL", "5 shares · US Stock", "USD", 5 * 270.40, 5 * 200.0),
    ("BTC", "0.05 BTC · Crypto", "USD", 0.05 * 88200.0, 0.05 * 80000.0),
    ("Deposit 45%", "100000 TRY · Deposit", "TRY", 100123.29, 100000.0),
    ("GBP", "1000 GBP · Forex", "TRY", 1000 * 56.915, 1000 * 40.0),
]
def try_value(a): return a[3] * (USDTRY if a[2] == "USD" else 1)
TOTAL = sum(try_value(a) for a in ASSETS)
GAIN = sum((a[3] - a[4]) * (USDTRY if a[2] == "USD" else 1) for a in ASSETS)
GAIN_PCT = GAIN / (TOTAL - GAIN) * 100

def money(v, cur="TRY", signed=False):
    sign = "+" if signed and v >= 0 else ("-" if v < 0 else "")
    sym = "$" if cur == "USD" else "₺"
    return f"{sign}{sym}{abs(v):,.2f}"
def pct(v): return f"{'+' if v >= 0 else '-'}{abs(v):.2f}%"

# ---------------------------------------------------------------- building blocks
def card(T, inner, pad="20px", gap="0", extra=""):
    return (f'<div style="background: {T["card"]}; border: {T["card_border"]}; border-radius: 16px; '
            f'padding: {pad}; display: flex; flex-direction: column; gap: {gap}; {extra}">{inner}</div>')

def action(T, label, kind="filled", href=None, icon_name=None, extra=""):
    """A button; in the prototype a link to the next screen."""
    base = ("display: flex; align-items: center; justify-content: center; gap: 8px; "
            "box-sizing: border-box; min-height: 52px; padding: 0 24px; border-radius: 26px; "
            "font: 600 15px Inter, sans-serif; text-decoration: none; cursor: pointer; ")
    if kind == "filled":
        st = base + f"background: {T['accent']}; color: {T['on_accent']}; border: none; "
    elif kind == "outlined":
        st = base + f"background: transparent; color: {T['text']}; border: 1px solid {T['border']}; "
    else:  # text
        st = ("display: inline-flex; align-items: center; justify-content: center; min-height: 44px; "
              "padding: 0 12px; background: transparent; border: none; border-radius: 22px; "
              f"color: {T['accent'] if T['name'] != 'wire' else T['text']}; font: 600 14px Inter, sans-serif; "
              "text-decoration: none; cursor: pointer; ")
        if T["name"] == "wire": st += "text-decoration: underline; "
    ic = icon(icon_name, 18, T["on_accent"] if kind == "filled" else T["text"]) if icon_name else ""
    if T["links"] and href:
        return f'<a href="{href}" style="{st}{extra}">{ic}{label}</a>'
    return f'<button type="button" style="{st}{extra}">{ic}{label}</button>'

def link_wrap(T, href, inner, style=""):
    """A tappable row: a link in the prototype, a button elsewhere."""
    st = f"display: block; width: 100%; padding: 0; border: none; background: none; text-align: left; color: inherit; font: inherit; text-decoration: none; cursor: pointer; {style}"
    if T["links"] and href:
        return f'<a href="{href}" style="{st}">{inner}</a>'
    return f'<button type="button" style="{st}">{inner}</button>'

_fid = [0]
def field(T, label, value, helper=None, kind="text", suffix=None):
    _fid[0] += 1
    fid = f"f{_fid[0]}"
    suf = f'<span style="display: flex">{suffix}</span>' if suffix else ""
    help_html = (f'<div style="font-size: 12px; color: {T["muted"]}; padding: 4px 16px 0">{helper}</div>'
                 if helper else "")
    return (f'<div style="display: flex; flex-direction: column">'
            f'<div style="background: {T["card"]}; border: {T["card_border"]}; border-radius: 12px; padding: 8px 16px; '
            f'display: flex; align-items: center; gap: 12px; min-height: 56px; box-sizing: border-box">'
            f'<div style="flex: 1; display: flex; flex-direction: column; gap: 2px; min-width: 0">'
            f'<label for="{fid}" style="font-size: 12px; color: {T["muted"]}">{label}</label>'
            f'<input id="{fid}" type="{kind}" value="{value}" readonly style="border: none; background: transparent; '
            f'color: {T["text"]}; font: 400 16px Inter, sans-serif; padding: 0; width: 100%; outline: none">'
            f'</div>{suf}</div>{help_html}</div>')

def appbar(T, title, back=None):
    b = ""
    if back is not None:
        btn = icon("back", 24, T["text"])
        st = ("display: flex; align-items: center; justify-content: center; width: 44px; height: 44px; "
              "border: none; background: none; border-radius: 22px; margin-left: -10px; cursor: pointer")
        b = (f'<a href="{back}" aria-label="Back" style="{st}">{btn}</a>' if T["links"]
             else f'<button type="button" aria-label="Back" style="{st}">{btn}</button>')
    return (f'<header style="height: 56px; flex: none; display: flex; align-items: center; gap: 8px; '
            f'padding: 0 16px; background: {T["bg"]}">{b}'
            f'<h1 style="margin: 0; font-size: 22px; font-weight: 500; color: {T["text"]}; '
            f'white-space: nowrap; overflow: hidden; text-overflow: ellipsis">{title}</h1></header>')

def navbar(T, selected):
    items = [("Home", "home", "Home.dc.html"), ("Add Asset", "add", "AddAsset.dc.html"),
             ("Profile", "person", "Profile.dc.html")]
    out = []
    for label, ic, href in items:
        sel = label == selected
        col = T["accent"] if (sel and T["name"] != "wire") else (T["text"] if sel else T["muted"])
        pill = (f'<span style="display: flex; align-items: center; justify-content: center; width: 64px; height: 32px; '
                f'border-radius: 16px; background: {T["accent_soft"] if sel else "transparent"}">{icon(ic, 24, col)}</span>')
        inner = (f'{pill}<span style="font-size: 12px; color: {col}; font-weight: {600 if sel else 500}">{label}</span>')
        st = ("display: flex; flex-direction: column; align-items: center; gap: 4px; flex: 1; "
              "text-decoration: none; background: none; border: none; padding: 12px 0 16px; cursor: pointer; font: inherit")
        cur = ' aria-current="page"' if sel else ""
        out.append(f'<a href="{href}"{cur} style="{st}">{inner}</a>' if T["links"]
                   else f'<button type="button"{cur} style="{st}">{inner}</button>')
    return (f'<nav aria-label="Main" style="flex: none; display: flex; background: {T["card"]}; '
            f'border-top: {T["card_border"]}">{"".join(out)}</nav>')

def screen(T, title, w, h, body, *, bar=None, nav=None, body_gap=16, body_pad="16px"):
    """A phone screen: app bar, body (scrolls in the prototype), bottom nav."""
    overflow = "overflow-y: auto; scrollbar-width: none;" if T["scroll"] else "overflow: hidden;"
    return (f'<div style="width: {w}px; height: {h}px; box-sizing: border-box; background: {T["bg"]}; '
            f'color: {T["text"]}; font-family: Inter, sans-serif; display: flex; flex-direction: column; '
            f'position: relative; overflow: hidden">'
            f'{bar or ""}'
            f'<main style="flex: 1; min-height: 0; {overflow} padding: {body_pad}; box-sizing: border-box; '
            f'display: flex; flex-direction: column; gap: {body_gap}px">{body}</main>'
            f'{navbar(T, nav) if nav else ""}</div>')

def page(T, title, root, w, h):
    return f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>{title}</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
{FONT}
<style>
body{{margin:0}}
a{{color:{T['accent']}}}a:hover{{color:{T['text']}}}
input::-webkit-outer-spin-button,input::-webkit-inner-spin-button{{margin:0}}
</style>
</helmet>
{root}
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{{"$preview":{{"width":{w},"height":{h}}}}}'>
class Component extends DCLogic {{
renderVals() {{
return {{}};
}}
}}
</script>
</body>
</html>
"""

def label(T, text, size=14, color=None, weight=400, extra=""):
    return f'<div style="font-size: {size}px; font-weight: {weight}; color: {color or T["text"]}; {extra}">{text}</div>'

def quiet(T, text, size=14, extra=""):
    return label(T, text, size, T["muted"], 400, extra)

def divider_or(T):
    line = f'<div style="flex: 1; height: 1px; background: {T["border"]}"></div>'
    return (f'<div style="display: flex; align-items: center; gap: 12px">{line}'
            f'<span style="font-size: 14px; color: {T["muted"]}">or</span>{line}</div>')

def logo(T):
    return (f'<div style="display: flex; flex-direction: column; align-items: center; gap: 8px">'
            f'{icon("chart", 56, T["accent"], "Riskfolio logo")}'
            f'<div style="font-size: 32px; font-weight: 700">Riskfolio</div></div>')

# ---------------------------------------------------------------- screens
def s_login(T, h):
    body = (
        f'<div style="height: 24px"></div>{logo(T)}'
        f'{quiet(T, "Know what you own. Know what you can handle.", 14, "text-align: center; margin-top: -8px")}'
        f'<div style="height: 8px"></div>'
        f'{field(T, "E-mail", "bilal@example.com", kind="email")}'
        f'{field(T, "Password", "riskfolio", kind="password", suffix=icon("eye", 22, T["muted"], "Show password"))}'
        f'<div style="display: flex; justify-content: flex-end; margin-top: -8px">{action(T, "Forgot password?", "text")}</div>'
        f'{action(T, "Sign In", "filled", "Home.dc.html")}'
        f'<div style="display: flex; justify-content: center; margin-top: -8px">{action(T, "New here? Create an account", "text", "SignUp.dc.html")}</div>'
        f'{divider_or(T)}'
        f'{action(T, "Continue with Google", "outlined", "Home.dc.html", "login")}'
    )
    return screen(T, "Sign in", 390, h, body, body_pad="32px 24px 24px")

def s_signup(T, h):
    body = (
        f'<div style="height: 8px"></div>{logo(T)}'
        f'{quiet(T, "Create your account", 14, "text-align: center; margin-top: -8px")}'
        f'<div style="height: 4px"></div>'
        f'{field(T, "Name", "Bilal Aytepe")}'
        f'{field(T, "E-mail", "bilal@example.com", kind="email")}'
        f'{field(T, "Password", "riskfolio", "At least 6 characters", kind="password", suffix=icon("eye", 22, T["muted"], "Show password"))}'
        f'{field(T, "Repeat password", "riskfolio", kind="password")}'
        f'{action(T, "Create Account", "filled", "RiskQuestion.dc.html")}'
        f'<div style="display: flex; justify-content: center; margin-top: -8px">{action(T, "Already have an account? Sign in", "text", "Main.dc.html")}</div>'
        f'{divider_or(T)}'
        f'{action(T, "Continue with Google", "outlined", "Home.dc.html", "login")}'
    )
    return screen(T, "Create account", 390, h, body, body_pad="24px 24px 24px", body_gap=14)

LOSS_OPTIONS = ["I do not want any loss", "Up to 3%", "Up to 7%", "Up to 15%",
                "Up to 22%", "Up to 35%", "More than 35%"]

def s_question(T, h):
    opts = []
    for o in LOSS_OPTIONS:
        sel = o == "Up to 15%"
        border = f"2px solid {T['accent']}" if sel else (T["card_border"] if T["card_border"] != "none" else "2px solid transparent")
        bg = T["accent_soft"] if sel else T["card"]
        mark = icon("check", 20, T["accent"] if T["name"] != "wire" else T["text"], "Selected") if sel else ""
        opts.append(
            f'<button type="button" aria-pressed="{"true" if sel else "false"}" style="display: flex; align-items: center; '
            f'justify-content: space-between; gap: 12px; min-height: 52px; padding: 12px 20px; border-radius: 16px; '
            f'border: {border}; background: {bg}; color: {T["text"]}; font: {600 if sel else 400} 15px Inter, sans-serif; '
            f'text-align: left; cursor: pointer">{o}{mark}</button>')
    progress = (f'<div style="height: 6px; border-radius: 3px; background: {T["card"]}; border: {T["card_border"]}">'
                f'<div style="width: 60%; height: 100%; border-radius: 3px; background: {T["accent"]}"></div></div>')
    body = (
        f'{quiet(T, "Question 6 of 10 · Your comfort with risk", 14)}{progress}'
        f'<h2 style="margin: 8px 0 0; font-size: 20px; line-height: 28px; font-weight: 600">In a bad year, what is the largest loss you could accept without selling?</h2>'
        f'{quiet(T, "A “bad year” is one of the worst 1 in 20 years.", 14, "margin-top: -6px")}'
        f'<div style="display: flex; flex-direction: column; gap: 8px">{"".join(opts)}</div>'
        f'<div style="flex: 1"></div>{action(T, "Next", "filled", "RiskResult.dc.html")}'
    )
    return screen(T, "Risk question", 390, h, body, bar=appbar(T, "Risk Assessment"), body_gap=12)

def scale_bar(T, level, filled_color=None):
    segs = []
    for i in range(1, 8):
        on = i <= level
        c = (filled_color or T["accent"]) if on else T["card"]
        b = T["card_border"] if not on else "none"
        segs.append(f'<div style="flex: 1; height: 10px; border-radius: 5px; background: {c}; border: {b}"></div>')
    return f'<div style="display: flex; gap: 6px">{"".join(segs)}</div>'

def s_result(T, h):
    parts = card(T,
        f'<div style="display: flex; justify-content: space-between">{label(T, "Ability to take risk", 15)}{label(T, "6 / 7", 15, weight=600)}</div>'
        f'<div style="display: flex; justify-content: space-between">{label(T, "Willingness to take risk", 15)}{label(T, "4 / 7", 15, weight=600)}</div>'
        f'{quiet(T, "Your level is the lower of the two.", 14)}', pad="16px 20px", gap="10px")
    gold = T["accent"] if T["name"] != "wire" else T["text"]
    body = (
        f'<div style="height: 24px"></div>'
        f'{label(T, "Your Risk Level", 18, weight=500, extra="text-align: center")}'
        f'<div style="text-align: center; font-size: 96px; line-height: 1; font-weight: 800; color: {gold}">4</div>'
        f'{quiet(T, "out of 7", 16, "text-align: center; margin-top: -8px")}'
        f'<div style="height: 8px"></div>{scale_bar(T, 4)}'
        f'<div style="display: flex; justify-content: space-between">{quiet(T, "1 · Cautious", 12)}{quiet(T, "7 · Daring", 12)}</div>'
        f'{quiet(T, "Portfolios at this level typically swing 5–10% a year.", 14, "text-align: center")}'
        f'{parts}<div style="flex: 1"></div>{action(T, "Continue", "filled", "Home.dc.html")}'
    )
    return screen(T, "Risk result", 390, h, body, body_pad="24px", body_gap=16)

def donut(T):
    r, sw, size = 92, 24, 220
    c = 2 * math.pi * r
    segs, start = [], 0.0
    vals = [try_value(a) for a in ASSETS]
    order = sorted(range(len(ASSETS)), key=lambda i: -vals[i])
    for k, i in enumerate(order):
        frac = vals[i] / TOTAL
        length = max(frac * c - 2, 0.5)
        segs.append(f'<circle cx="110" cy="110" r="{r}" fill="none" stroke="{T["chart"][k]}" stroke-width="{sw}" '
                    f'stroke-dasharray="{length:.2f} {c:.2f}" stroke-dashoffset="{-start:.2f}" transform="rotate(-90 110 110)"/>')
        start += frac * c
    alloc = ", ".join(f"{ASSETS[i][0]} {vals[i] / TOTAL * 100:.1f}%" for i in order)
    svg = (f'<svg role="img" aria-label="Allocation: {alloc}" width="{size}" height="{size}" viewBox="0 0 220 220">'
           f'{"".join(segs)}</svg>')
    centre = (f'<div style="position: absolute; inset: 0; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 4px">'
              f'{quiet(T, "Total Balance", 12)}{label(T, money(TOTAL), 20, weight=700)}</div>')
    legend = []
    for k, i in enumerate(order):
        legend.append(f'<div style="display: flex; align-items: center; gap: 6px">'
                      f'<span style="width: 10px; height: 10px; border-radius: 5px; background: {T["chart"][k]}; flex: none"></span>'
                      f'<span style="font-size: 12px">{ASSETS[i][0]} {vals[i] / TOTAL * 100:.1f}%</span></div>')
    return (f'<div style="position: relative; width: 220px; height: 220px; align-self: center">{svg}{centre}</div>',
            f'<div style="display: flex; flex-wrap: wrap; justify-content: center; gap: 8px 16px">{"".join(legend)}</div>')

def segmented(T, options, selected):
    out = []
    for i, o in enumerate(options):
        sel = o == selected
        radius = "18px 0 0 18px" if i == 0 else ("0 18px 18px 0" if i == len(options) - 1 else "0")
        out.append(f'<button type="button" aria-pressed="{"true" if sel else "false"}" style="flex: 1; height: 40px; border: 1px solid {T["border"]}; '
                   f'margin-left: {"0" if i == 0 else "-1px"}; border-radius: {radius}; background: {T["accent_soft"] if sel else "transparent"}; '
                   f'color: {T["text"]}; font: {600 if sel else 500} 14px Inter, sans-serif; cursor: pointer">{o}</button>')
    return f'<div role="group" style="display: flex; width: 220px; align-self: center">{"".join(out)}</div>'

def s_home(T, h):
    ring, legend = donut(T)
    gain_col = T["profit"]
    gain = (f'<div style="display: flex; align-items: center; justify-content: center; gap: 6px">'
            f'{icon("up", 16, gain_col)}<span style="font-size: 15px; font-weight: 600; color: {gain_col}">'
            f'{money(GAIN, signed=True)} ({pct(GAIN_PCT)})</span>{quiet(T, "all time", 12)}</div>')
    summary = card(T, f'{ring}{segmented(T, ["1D", "1W", "All"], "All")}{gain}{legend}', pad="24px 20px 20px", gap="18px")
    live = (f'<div style="display: flex; align-items: center; gap: 6px; margin-top: -6px">'
            f'{icon("info", 14, T["muted"])}{quiet(T, "Live prices · updated 09:41", 12)}</div>')
    fit_col = T["profit"]
    risk_row = card(T, link_wrap(T, "RiskCheck.dc.html",
        f'<div style="display: flex; align-items: center; gap: 10px; min-height: 28px">'
        f'{icon("shield", 20, T["accent"] if T["name"] != "wire" else T["text"])}{quiet(T, "Risk", 14)}'
        f'<span style="font-size: 14px; font-weight: 600; margin-left: 2px">You 4 · Portfolio 5</span>'
        f'<span style="display: flex; align-items: center; gap: 4px; font-size: 13px; color: {fit_col}; flex: 1">{icon("check", 16, fit_col)}Fits you</span>'
        f'{icon("chevron", 20, T["muted"])}</div>'), pad="12px 16px")
    tip = card(T, link_wrap(T, "RiskCheck.dc.html",
        f'<div style="display: flex; align-items: center; gap: 10px; min-height: 28px">'
        f'{icon("warn", 20, T["warn"])}<span style="flex: 1; font-size: 14px">Crypto is 35% of your portfolio</span>'
        f'{icon("chevron", 20, T["muted"])}</div>'), pad="12px 16px")
    tiles = []
    for name, sub, cur, val, cost in ASSETS:
        gain_v, gain_p = val - cost, (val - cost) / cost * 100
        extra = quiet(T, f"≈ {money(val * USDTRY)}", 13) if cur == "USD" else ""
        col = T["profit"] if gain_v >= 0 else T["loss"]
        tiles.append(card(T,
            f'<div style="display: flex; align-items: center; gap: 12px">'
            f'<div style="flex: 1; min-width: 0">{label(T, name, 16, weight=500)}{quiet(T, sub, 13, "margin-top: 2px")}{extra}</div>'
            f'<div style="text-align: right">{label(T, money(val, cur), 14, weight=600)}'
            f'<div style="font-size: 12px; color: {col}; margin-top: 2px">{money(gain_v, cur, True)} ({pct(gain_p)})</div></div></div>',
            pad="14px 16px"))
    body = (f'{summary}{live}{risk_row}{tip}'
            f'<h2 style="margin: 8px 0 0; font-size: 18px; font-weight: 600">Your Assets</h2>'
            f'<div style="display: flex; flex-direction: column; gap: 8px">{"".join(tiles)}</div>')
    return screen(T, "Home", 390, h, body, bar=appbar(T, "Good morning, Bilal"), nav="Home", body_gap=12)

def chip(T, text, sel):
    return (f'<button type="button" aria-pressed="{"true" if sel else "false"}" style="height: 36px; padding: 0 14px; border-radius: 8px; '
            f'border: 1px solid {T["accent"] if sel and T["name"] != "wire" else T["border"]}; '
            f'background: {T["accent_soft"] if sel else "transparent"}; color: {T["text"]}; '
            f'font: {600 if sel else 500} 14px Inter, sans-serif; cursor: pointer">{text}</button>')

def s_add(T, h):
    chips = "".join(chip(T, t, t == "US Stock") for t in ["BIST", "US Stock", "Crypto", "Gold", "Silver", "Forex", "Deposit"])
    sugg = []
    for sym, name in [("AAPL", "Apple Inc."), ("AAP", "Advance Auto Parts, Inc.")]:
        sugg.append(f'<button type="button" style="display: flex; flex-direction: column; align-items: flex-start; gap: 2px; '
                    f'width: 100%; padding: 10px 16px; border: none; background: none; color: {T["text"]}; text-align: left; cursor: pointer; font: inherit">'
                    f'<span style="font-size: 14px; font-weight: 600">{sym}</span>'
                    f'<span style="font-size: 13px; color: {T["muted"]}">{name}</span></button>')
    suggestions = card(T, "".join(sugg), pad="4px 0", extra="margin-top: -8px")
    body = (
        f'{quiet(T, "Asset type", 14)}'
        f'<div style="display: flex; flex-wrap: wrap; gap: 8px; margin-top: -8px">{chips}</div>'
        f'{field(T, "Symbol", "AAP", suffix=icon("search", 22, T["muted"]))}'
        f'{suggestions}'
        f'{field(T, "Quantity (shares)", "5", kind="text")}'
        f'{field(T, "Purchase price per share ($)", "200", kind="text")}'
        f'{quiet(T, "US stocks are tracked in dollars, so no exchange rate is needed.", 12, "margin-top: -6px")}'
        f'<div style="flex: 1"></div>{action(T, "Add Asset", "filled", "Home.dc.html")}'
    )
    return screen(T, "Add asset", 390, h, body, bar=appbar(T, "Add Asset"), nav="Add Asset", body_gap=14)

def s_riskcheck(T, h):
    gold = T["accent"] if T["name"] != "wire" else T["text"]
    levels = card(T,
        f'<div style="display: flex; justify-content: space-between; align-items: baseline">{quiet(T, "Your risk profile", 14)}{label(T, "4 / 7", 16, weight=600)}</div>'
        f'{scale_bar(T, 4)}'
        f'<div style="display: flex; justify-content: space-between; align-items: baseline; margin-top: 8px">{quiet(T, "Your portfolio", 14)}{label(T, "5 / 7", 16, weight=600)}</div>'
        f'{scale_bar(T, 5, T["chart"][1] if T["name"] != "wire" else T["muted"])}'
        f'<div style="display: flex; align-items: center; gap: 8px; margin-top: 8px; color: {T["profit"]}; font-weight: 600; font-size: 15px">{icon("check", 20, T["profit"])}Fits your profile</div>'
        f'{quiet(T, "The two levels are less than 2 steps apart.", 14)}', gap="10px")
    how = card(T,
        f'{label(T, "How it is measured", 16, weight=600)}'
        f'{label(T, "Annual volatility: 13.8%", 15)}'
        f'{quiet(T, "We take the daily price changes of your assets over the last year (213 days with prices for all of them), weigh them by value and annualize: σ = √(wᵀΣw) × √252.", 13, "line-height: 19px")}', gap="8px")
    sugg = card(T,
        f'{label(T, "Suggestions", 16, weight=600)}'
        f'<div style="display: flex; gap: 10px; align-items: flex-start">{icon("warn", 20, T["warn"])}'
        f'<div style="display: flex; flex-direction: column; gap: 4px">{label(T, "Crypto is 35% of your portfolio", 15, weight=600)}'
        f'{quiet(T, "Crypto prices often swing more than 50% in a year. For level 4, keeping it under 10% limits the damage of a crash.", 13, "line-height: 19px")}</div></div>'
        f'{quiet(T, "General information based on your answers and holdings, not investment advice.", 12, "font-style: italic")}', gap="12px")
    body = f'{levels}{how}{sugg}'
    return screen(T, "Risk check", 390, h, body, bar=appbar(T, "Risk Check", back="Home.dc.html"), body_gap=12)

def s_profile(T, h):
    gold = T["accent"] if T["name"] != "wire" else T["text"]
    user = card(T, f'<div style="display: flex; align-items: center; gap: 16px">{icon("person", 26, gold)}'
                   f'<div>{label(T, "Bilal", 17, weight=600)}{quiet(T, "Age 27 · bilal@example.com", 13, "margin-top: 2px")}</div></div>',
                pad="18px 20px")
    risk = card(T, f'{quiet(T, "Your Risk Level", 14)}'
                   f'<div style="font-size: 28px; font-weight: 700; color: {gold}">4 / 7</div>'
                   f'{action(T, "Retake Risk Test", "filled", "RiskQuestion.dc.html", extra="margin-top: 8px")}', gap="6px")
    settings = card(T, link_wrap(T, "Settings.dc.html",
        f'<div style="display: flex; align-items: center; gap: 16px; min-height: 44px">{icon("gear", 24, T["text"])}'
        f'<div style="flex: 1">{label(T, "Settings", 16, weight=500)}{quiet(T, "Name and age", 13)}</div>{icon("chevron", 20, T["muted"])}</div>'),
        pad="12px 20px")
    body = f'{user}{risk}{settings}{action(T, "Sign Out", "outlined", "Main.dc.html")}'
    return screen(T, "Profile", 390, h, body, bar=appbar(T, "Profile"), nav="Profile", body_gap=16)

def s_settings(T, h):
    body = (f'{field(T, "Name", "Bilal", "Used in the greeting on Home")}'
            f'{field(T, "Age", "27", "Fills in the age question when you retake the risk test")}'
            f'{quiet(T, "Saved on this phone only. Leave a field empty to remove it.", 12)}'
            f'<div style="height: 8px"></div>{action(T, "Save", "filled", "Profile.dc.html")}')
    return screen(T, "Settings", 390, h, body, bar=appbar(T, "Settings", back="Profile.dc.html"), body_pad="24px", body_gap=16)

SCREENS = [  # file, title, builder, row, height (static), wireframe note
    ("Main.dc.html", "Sign in", s_login, 0, 844,
     "Sign in: e-mail and password, or Google. Links to Create account and Forgot password."),
    ("SignUp.dc.html", "Create account", s_signup, 0, 844,
     "Create account: name, e-mail, password twice (6+ characters). New accounts go to the risk test."),
    ("RiskQuestion.dc.html", "Risk test question", s_question, 0, 844,
     "Risk test: 10 questions in two parts (ability, willingness). One question per screen, progress bar, hint, answer cards."),
    ("RiskResult.dc.html", "Risk result", s_result, 0, 844,
     "Result: level 1–7 = the lower of ability and willingness, with the typical yearly swing of that level."),
    ("Home.dc.html", "Home", s_home, 1, 1290,
     "Home: greeting by time of day, ring chart with the total in the middle, 1D/1W/All gains, one-line risk row, top suggestion, assets list."),
    ("AddAsset.dc.html", "Add asset", s_add, 1, 844,
     "Add asset: 7 types as chips. Ticker search shows matches from the 3rd letter. US stocks and crypto are entered in dollars."),
    ("RiskCheck.dc.html", "Risk check", s_riskcheck, 1, 844,
     "Risk check: profile level vs measured portfolio level, how volatility is measured, and suggestions."),
    ("Profile.dc.html", "Profile", s_profile, 1, 844,
     "Profile: user card, risk level with Retake, Settings, Sign Out."),
    ("Settings.dc.html", "Settings", s_settings, 1, 844,
     "Settings: name (greeting) and age (pre-fills the risk test)."),
]

def build(kind, root):
    T = {"wire": WIRE, "mock": MOCK, "proto": PROTO}[kind]
    title = {"wire": "Riskfolio — Wireframes", "mock": "Riskfolio — Mockups", "proto": "Riskfolio — Prototype"}[kind]
    proj = os.path.join(root, "project")
    os.makedirs(proj, exist_ok=True)
    boards, order, notes = {}, [], {}
    gap_x, row_gap = 80, 120
    note_h = 200 if kind == "wire" else 0
    row1_y = 0
    row2_y = 844 + (note_h + 40 if kind == "wire" else 0) + row_gap + 300
    xs = [0, 0]
    for f, t, fn, row, hh, note in SCREENS:
        h = 844 if kind == "proto" else hh
        y = row1_y if row == 0 else row2_y
        x = xs[row]
        xs[row] += 390 + gap_x
        boards[f] = {"x": x, "y": y, "w": 390, "h": h, "title": t}
        if kind == "proto":
            boards[f]["is_interactive"] = True
        order.append(f)
        with open(os.path.join(proj, f), "w") as fh:
            fh.write(page(T, f"Riskfolio · {t}", fn(T, h), 390, h))
        if kind == "wire":
            notes["n_" + f.split(".")[0]] = {"x": x, "y": y + h + 40, "w": 390, "text": note, "fill": "gray", "size": "s"}
    row_titles = {
        "wire": ("Wireframes · Onboarding", "Wireframes · Main app"),
        "mock": ("Mockups · Onboarding", "Mockups · Main app"),
        "proto": ("Prototype · Onboarding", "Prototype · Main app"),
    }[kind]
    notes["t_row1"] = {"x": 0, "y": row1_y - 300, "text": row_titles[0], "kind": "title1", "maxW": xs[0] - gap_x}
    notes["t_row2"] = {"x": 0, "y": row2_y - 300, "text": row_titles[1], "kind": "title1", "maxW": xs[1] - gap_x}
    if kind == "proto":
        notes["how"] = {"x": xs[0] + 40, "y": 0, "w": 360, "fill": "orange", "size": "m",
                        "text": "How to use: press Play on “Sign in” and tap through.\n\nSign In / Google → Home. Create an account → risk test → result → Home. Home: risk row and suggestion → Risk Check; bottom tabs → Add Asset, Profile. Profile → Settings, Retake, Sign Out."}
    if kind == "mock":
        notes["how"] = {"x": xs[0] + 40, "y": 0, "w": 360, "fill": "orange", "size": "m",
                        "text": "Colors from the app (lib/app_theme.dart): navy #0F172A, card #1E293B, gold #F59E0B, green #10B981, red #F87171 (lighter than the app's #EF4444 so small text stays readable on navy). Type: Inter. Sample portfolio data."}
    if kind == "wire":
        notes["how"] = {"x": xs[0] + 40, "y": 0, "w": 360, "fill": "gray", "size": "m",
                        "text": "Low-fidelity layout of every screen in the app: structure, content and navigation only, no colors. See Mockups for the visual design and Prototype for the clickable flow."}
    index = {"v": 3, "createdOnFiles": {"v": 1, "at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")},
             "title": title, "launch": {"view": "canvas"}, "pages": [], "boards": boards, "order": order,
             "notes": notes, "designSystems": []}
    with open(os.path.join(proj, "canvas.json"), "w") as fh:
        json.dump(index, fh, ensure_ascii=False, indent=1)

if __name__ == "__main__":
    for kind in ["wire", "mock", "proto"]:
        build(kind, f"/home/claude/designs/{kind}")
    print("total", money(TOTAL), "gain", money(GAIN, signed=True), pct(GAIN_PCT))

def export_plain(kind, path):
    """One self-contained HTML page holding every screen side by side, each
    a .screen element, for Figma's HTML import (no design-canvas runtime)."""
    T = {"wire": WIRE, "mock": MOCK}[kind]
    parts = []
    for f, t, fn, row, hh, note in SCREENS:
        html = fn(T, hh)
        html = html.replace('<div style="width: 390px;', f'<div class="screen" id="{t.replace(" ", "-")}" aria-label="{t}" style="width: 390px;', 1)
        parts.append(html)
    doc = f"""<!doctype html><html lang="en"><head><meta charset="utf-8"><title>Riskfolio</title>
<style>body{{margin:0;padding:40px;background:#E5E5E5;font-family:Inter,sans-serif}}
.row{{display:flex;gap:80px;align-items:flex-start}} input{{font-family:Inter,sans-serif}}</style></head>
<body><div class="row">{''.join(parts)}</div></body></html>"""
    open(path, "w").write(doc)

if len(sys.argv) > 1 and sys.argv[1] == "plain":
    export_plain("wire", "/home/claude/designs/figma_wire.html")
    export_plain("mock", "/home/claude/designs/figma_mock.html")
