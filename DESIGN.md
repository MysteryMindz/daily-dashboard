# Daybook design system

## Direction

Operate mode: a quiet, capable daily ledger. The interface uses a paper-and-ink sensibility without imitation textures—warm neutral canvases, deep green actions, clear black type, restrained domain colors, and native Material controls. Density is moderate: scannable on a laptop, comfortable for one-handed phone entry.

## Tokens

- Seed / primary: `#315C53`
- Light canvas: `#F7F8F5`
- Dark canvas: `#111412`
- Dark card: `#1B201D`
- Radius: 12 px controls, 20 px cards
- Major page padding: 24 px
- Component gaps: 8, 12, 14, 16, 20, 24 px
- Typography: platform Material type with weight, scale, and color—not decoration—for hierarchy
- Domain accents: water blue, nutrition orange, sleep indigo, workout red, money teal, notes amber

## Responsive behavior

- Under 900 px: five-item Material navigation bar with central Quick Add and a More hub.
- At 900 px and above: persistent 230 px sidebar and top utility bar.
- Metrics restructure from four columns to two to one; they never become a stretched phone row.
- Phone editors use near-full-height bottom sheets; desktop editors use bounded dialogs.
- Lists, tabs, chips, and calendar controls retain touch targets and keyboard accessibility.

## Component rules

- Cards group real data or a coherent empty state; avoid nested cards.
- Filled buttons are reserved for the primary action in the current region.
- Empty states explain the next useful action and never blame the user.
- Destructive actions require confirmation.
- Loading and database failures have explicit full-screen states.
- Charts are deterministic summaries, not decorative sparklines.
- No gradients, glass effects, decorative shadows, emoji icons, or gamification noise.
