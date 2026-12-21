# Riskfolio — Design

The design lives in one Figma file with three pages:

| Page | What it is | Link |
|---|---|---|
| Wireframes | Grey, low-fidelity layout of all 9 screens | [Open](https://www.figma.com/design/7Uqqtfn9hqFV2WOB6BQZfA/Riskfolio?node-id=3-613) |
| Mockups | Final colours, type and sample data | [Open](https://www.figma.com/design/7Uqqtfn9hqFV2WOB6BQZfA/Riskfolio?node-id=0-1) |
| Prototype | Clickable flow (23 links), starts at Sign in; Home scrolls with a fixed bottom bar | [Play](https://www.figma.com/proto/7Uqqtfn9hqFV2WOB6BQZfA/Riskfolio?node-id=3-3&starting-point-node-id=3%3A3) |

Screens: Sign in, Create account, Risk test question, Risk result, Home, Add asset, Risk check, Profile, Settings.

## Prototype flow

- Sign in → Home (Sign In / Google), → Create account
- Create account → Risk test question; → Sign in
- Risk test question → Risk result → Home
- Home: risk row and insight → Risk check (back → Home)
- Bottom bar: Home · Add Asset · Profile
- Add asset: Add Asset → Home
- Profile: Retake Risk Test → Risk test question; Settings → Settings (Save/back → Profile); Sign Out → Sign in

## Files

- `figma-import/wireframes.html`, `figma-import/mockups.html` — the screens as plain HTML, imported into Figma with the Figma MCP `html_to_figma` tool (one frame per `.screen`).
- `generate_screens.py` — generates those HTML files from the app's colours and sample data (`python3 generate_screens.py plain`).
