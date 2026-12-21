# Revera design reference

A map of the brand tokens and the components that build the website
(`apps/web`) and the macOS app (`apps/mac`). It is a reference for changing
things consistently, not a spec.

## Principles

- **Centered.** Every section is a centered column: eyebrow, heading, body,
  then controls, all `text-align: center` inside a capped `max-width`. No
  left/right split layouts.
- **The notch is the mark.** The brand symbol is the notch itself — a black
  rounded pill. It appears as the app icon, the favicon, the footer EQ pill,
  and the live demo.
- **Warm and quiet.** Off-white paper, near-black ink, a single amber accent.
  Colour comes from content (artwork, feature accents), not chrome.
- **Motion is a reward, not a toll.** Things react to hover, pointer and
  click; nothing depends on scrolling to be usable. All motion is disabled
  under `prefers-reduced-motion`.

## Tokens

Defined in `apps/web/src/styles/site.css` (`:root`).

| Token | Value | Use |
| --- | --- | --- |
| `--paper` | `#f4f5f7` | Page background |
| `--ink` | `#000` | Text, solid buttons, footer |
| `--soft` | `rgb(0 0 0 / 0.56)` | Secondary text |
| `--line` | `rgb(0 0 0 / 0.1)` | Borders, rails |
| `--card` | `#fff` | Cards, chips |
| `--accent` | `#ffc861` (amber) | Default accent, bullets, highlights |
| app accent | `#9AD1FF` (blue) | macOS app default `accentHex` |

- **Type:** Mona Sans (`--font-mona`), variable weight 400–800, width 75–125%.
  Headings are tight (`letter-spacing: -0.03em`), heavy (700–800).
- **Radius:** pills `999px` (buttons, chips), cards `16px`, footer `40px` top.
- **Feature accents** (`apps/web/src/features/story/story-features.ts`): music
  `#FFC861`, calendar `#7CC4FF`, shelf `#8FE3B0`, timer `#FFB36B`, hud
  `#FFFFFF`, battery `#6BE38A`, mirror `#C4A6FF`.

## Website components (`apps/web/src`)

### Notch — `features/notch/components/Notch.tsx`
The live demo of the app. Fixed at top-centre, interactive on its own:
hover or click opens it, tabs switch Home / Shelf / Timer, play/pause, a
draggable seek edge, a countdown. Opens and closes through the reducer in
`state/notch-state.ts` (never from scroll). Closes on scroll-down so it never
floats over content. Styled in `styles/notch.css` with `@property` custom
properties driven by a spring (`motion/useNotchMotion.ts`).

### Hero — `features/hero/Hero.tsx`
Centered: big `Revera` wordmark, one-line pitch, Download + How-to-install
buttons. Floating feature chips drift toward the notch as the page scrolls
(`--dx`/`--dy` set per frame).

### FeatureShowcase — `features/showcase/FeatureShowcase.tsx`
Centered column: accent eyebrow, feature title, description, then a centred
row of chips (`.feature-chip`). Clicking a chip updates the copy **and** opens
the live notch above to that feature. Reuses copy from `story-features.ts`.

### Changelog timeline — `app/changelog/Timeline.tsx` (+ `page.tsx`)
Centered hero, then release cards on a rail: version pill, date, node dot, and
category badges (`New` green, `Improved` violet, `Fixed` amber, `Updated`
blue). Interactive: filter chips narrow the list and dim other groups; cards
fade up on scroll via `IntersectionObserver`. Styled in `styles/changelog.css`.

### FooterMark — `components/FooterMark.tsx`
The giant `Revera` wordmark. Dim by default; a white radial light follows the
pointer across the letters (`--mx`/`--my`), clipped to the text.

### SiteFooter — `components/SiteFooter.tsx`
Black panel, rounded top, animated gradient hairline, an EQ-bar notch that
scrolls to top, a centered pitch, one slim link row (`.footer-nav`), a meta
line, and FooterMark.

### Buttons — `.button` in `styles/site.css`
Pill, ink fill, white text; `.ghost` outline variant; `.big` for hero/install.
Lift on hover, press on active.

## macOS app (`apps/mac`)

- **App icon** — `branding/make_icon.py` → `Revera/Resources/Assets.xcassets/AppIcon.appiconset`.
  A Liquid-Glass squircle: sky→indigo gradient, amber bloom, top gloss, rim
  light, and the black notch pill with an amber halo.
- **Installer** — `branding/make_dmg_bg.py` + `make-dmg.sh` build a branded DMG
  (blue→amber wash, arrow, drag-to-Applications).
- **Notch window** — `Revera/Notch/Window/`. `NotchPanel` is a borderless
  non-activating panel; `NotchSpace` parks it in its own private Space so it
  stays welded under the physical notch through Space switches.

## Where to change what

- Colours and type: `apps/web/src/styles/site.css` `:root`.
- A section's look: its own file above, then its CSS block in `site.css`
  (or `changelog.css` / `notch.css`).
- Feature copy and accents: `apps/web/src/features/story/story-features.ts`.
- Links: `apps/web/src/lib/links.ts`.
- Icon or DMG art: regenerate from `apps/mac/branding/`.
