---
name: DailyDashboard
description: A quiet, capable Material 3 ledger for everyday tracking.
colors:
  ledger-green: "#315C53"
  warm-canvas: "#F7F8F5"
  ink-canvas: "#111412"
  paper: "#FFFFFF"
  ink-card: "#1B201D"
  water-blue: "#2196F3"
  nutrition-orange: "#FF9800"
  sleep-indigo: "#3F51B5"
  workout-red: "#F44336"
  money-teal: "#009688"
  notes-amber: "#FFA000"
typography:
  headline:
    fontWeight: 700
  title:
    fontWeight: 700
  metric:
    fontWeight: 700
  brand:
    fontWeight: 800
rounded:
  progress: "8px"
  icon-tile: "10px"
  control: "12px"
  field: "14px"
  quick-add-tile: "16px"
  card: "20px"
spacing:
  micro: "4px"
  compact: "8px"
  navigation: "12px"
  field-gap: "14px"
  standard: "16px"
  roomy: "20px"
  page: "24px"
components:
  card:
    backgroundColor: "{colors.paper}"
    rounded: "{rounded.card}"
    padding: "{spacing.standard}"
  card-dark:
    backgroundColor: "{colors.ink-card}"
    rounded: "{rounded.card}"
    padding: "{spacing.standard}"
  filled-field:
    rounded: "{rounded.field}"
  navigation-item:
    rounded: "{rounded.control}"
    padding: "3px 16px"
  sidebar-primary-action:
    backgroundColor: "{colors.ledger-green}"
    textColor: "{colors.paper}"
    height: "46px"
  quick-add-tile:
    rounded: "{rounded.quick-add-tile}"
  metric-icon-tile:
    rounded: "{rounded.icon-tile}"
    size: "36px"
---

# Design System: DailyDashboard

## Overview

**Creative North Star: "The Quiet Ledger"**

DailyDashboard is an Operate-mode interface: it should help one person record and review everyday information with little ceremony. The visual world feels like a well-kept personal ledger without imitating paper texture—warm neutral canvases, clear ink-like type, restrained borders, and a deep green that reliably marks action and selection.

The system stays native to Material 3. Hierarchy comes from weight, spacing, tonal surfaces, and purposeful domain accents rather than decoration. Desktop is compact and scan-friendly; phone layouts remain comfortable for one-handed entry. Empty, loading, and failure states are first-class parts of the system, not afterthoughts.

**Key Characteristics:**

- Quiet, capable, and private rather than playful or performative.
- Flat, bordered surfaces on warm neutral canvases.
- Deep green actions with small, semantic domain-color cues.
- Moderate density with responsive navigation and entry surfaces.
- Native Material 3 controls, icons, and interaction expectations.

## Colors

The palette is warm and low-noise: one grounded green carries the interface while brighter colors identify tracked domains in small doses.

### Primary

- **Ledger Green:** The seed color for the Material scheme, primary actions, brand mark, selected navigation, and general-purpose record types.

### Secondary

- **Water Blue:** Water metrics, icons, and progress.
- **Nutrition Orange:** Food and calorie metrics.
- **Sleep Indigo:** Sleep metrics and sleep records.
- **Workout Red:** Workout records and exercise-related emphasis.
- **Money Teal:** Spending and transaction cues.
- **Notes Amber:** Note records and note-related emphasis.

### Neutral

- **Warm Canvas:** The light-mode application background.
- **Paper:** Light-mode cards and contained surfaces.
- **Ink Canvas:** The dark-mode application background.
- **Ink Card:** Dark-mode cards and contained surfaces.

### Named Rules

**The Green Means Action Rule.** Use Ledger Green for the primary action or active destination in a region; do not turn every control into an accent.

**The Accent Is Evidence Rule.** Domain colors identify meaning through icons, progress, and light tints. They do not become full-screen themes or decorative color fields.

## Typography

**Display Font:** Flutter Material 3 platform sans-serif

**Body Font:** Flutter Material 3 platform sans-serif

**Character:** Typography is direct, familiar, and highly legible. DailyDashboard inherits the platform Material scale; the implementation changes weight where stronger hierarchy is needed instead of introducing a decorative typeface.

### Hierarchy

- **Headline** (700): Page greetings and primary page titles use the Material headline role with a bold weight.
- **Title** (700): Section headings and destination-card labels use the Material title role with a bold weight.
- **Metric** (700): Daily totals use the Material headline-small role with a bold weight for rapid scanning.
- **Brand** (800): The DailyDashboard wordmark in the shell is the strongest text weight in the interface.
- **Body:** Descriptions, dates, field content, and empty-state guidance retain native Material body roles.
- **Label:** Metadata, goals, navigation labels, and compact control text retain native Material label roles.

### Named Rules

**The Weight Before Novelty Rule.** Build hierarchy with the existing Material roles and weights; do not add display fonts, all-caps styling, or ornamental type.

## Layout

Pages use a consistent 24px outer inset and a recurring 8–24px spacing rhythm. The shell top bar is 64px high. At widths of 900px and above, a persistent 230px sidebar exposes the full destination set and a full-width Quick add action; narrower layouts use a five-item bottom navigation bar for Home, Plan, Add, Track, and More.

Dashboard metrics respond from four columns at wide content widths to two columns at 520px and one column below that threshold. The More hub uses two columns on compact screens and three above 600px. Quick add uses a three-column grid, expanding to five above 500px.

Record entry changes modality with available width. At 700px and above it is a bounded dialog with a maximum size of 620×820px; below 700px it becomes a safe-area bottom sheet at 94% of the available height. Content remains scrollable, and horizontal control groups such as segmented filters scroll rather than compressing labels.

**The Same Task, Right Container Rule.** Preserve the same information and actions across sizes; adapt the shell, column count, and editor container rather than creating a reduced mobile feature set.

## Elevation & Depth

DailyDashboard is flat by default. Cards have zero elevation and gain separation through a paper surface, a subtle outline-variant border, and generous spacing. The top bar and sidebar use single divider borders. Filled fields use a tonal surface wash; floating snackbars are the only framework component intentionally allowed to leave the base plane.

### Named Rules

**The Flat-By-Default Rule.** Do not add decorative shadows. Use tonal layers, borders, and spacing to establish depth.

## Shapes

Rounded geometry is restrained and systematic. Cards and destination containers use generous 20px corners. Shell navigation items and snackbars use 12px corners; filled fields and date tiles use 14px corners; quick-add tiles use 16px corners. Metric icon washes use 10px corners, while progress tracks use 8px rounding. These values create a soft interface without making every element pill-shaped.

**The Container Owns the Curve Rule.** Apply the larger radius to the grouping surface and smaller radii to the controls and indicators inside it. Avoid nested cards and competing rounded containers.

## Components

### Buttons

- **Shape:** Native Material 3 button geometry; shell navigation controls use the 12px control language where their shape is explicitly set.
- **Primary:** Filled buttons carry the current region's main action, most often Quick add or Save, with Ledger Green and a leading Material icon when useful. The desktop sidebar action has a 46px minimum height.
- **Secondary:** Outlined buttons support contextual next steps such as Add reminder. Text buttons handle quiet actions such as Cancel or the editor app-bar Save action.
- **States:** Hover, focus, press, disabled, and keyboard behavior remain framework-owned Material states.

### Chips

- **Style:** Native Material chips show compact status, such as Local only or Cloud ready. Segmented buttons group mutually exclusive filters such as Today, Upcoming, Completed, and Alarms.
- **State:** Selection uses the generated Material color scheme; domain accents are not used as arbitrary selected states.

### Cards / Containers

- **Corner Style:** Generously rounded (20px).
- **Background:** Paper in light mode and Ink Card in dark mode.
- **Shadow Strategy:** No card elevation; depth comes from tonal contrast and a subtle outline-variant border.
- **Internal Padding:** 16px for metric cards, 18–20px where richer content needs more breathing room.
- **Use:** A card groups real data or one coherent empty state. Do not wrap a card inside another card.

### Inputs / Fields

- **Style:** Filled, borderless Material fields on a translucent surface-container-highest wash with 14px corners.
- **Rhythm:** Stack fields at a consistent 14px gap; forms use 20px horizontal insets and a 24px closing gap before the main Save action.
- **Focus / Error / Disabled:** Use Flutter's native Material treatment and validation messages. Disabled rows remain visible when they explain an unavailable capability.

### Navigation

- **Desktop:** A 230px persistent sidebar shows all nine destinations, a selected tonal tile, the DailyDashboard mark, and a bottom Quick add button.
- **Mobile:** A compact five-item NavigationBar keeps Home, Plan, Add, Track, and More reachable. Add opens the quick-entry sheet instead of switching pages; More reveals secondary destinations.
- **Top Bar:** A 64px utility row provides context, sync status on desktop, and Search on all sizes.
- **Keyboard:** Ctrl+N invokes Quick add in desktop-class environments.

### Metric Cards

Metric cards pair a 36px softly tinted icon tile with a right-aligned goal or status, a bold value, a quiet label, and an optional 6px progress track. Their domain accent is semantic and localized; the card surface remains neutral.

### Empty, Loading & Error States

Empty states center a 46px outline icon, a concise title, helpful next-step copy, and an optional action inside the relevant container. Startup loading centers the DailyDashboard icon, the message “Opening DailyDashboard…”, and a progress indicator. Database failure uses a full-screen error state with a 52px icon, a clear title, and the underlying message.

### Quick Add

Quick add is the signature entry pattern. It appears as the primary shell action and opens a native bottom sheet containing a responsive grid of semantic record types. Each tile uses a 16px corner radius, a light 10% domain tint, a Material icon, and a compact label.

## Do's and Don'ts

### Do:

- **Do** keep one unmistakable filled primary action in the current region.
- **Do** preserve the 24px page inset, 20px card radius, and established 8–24px spacing rhythm.
- **Do** use domain accents only where they clarify what is being tracked.
- **Do** provide explicit, useful empty, loading, error, validation, and disabled states.
- **Do** keep phone entry comfortable and desktop review scan-friendly.

### Don't:

- **Don't** add gradients, glass effects, decorative shadows, or texture simulations.
- **Don't** add emoji icons, ornamental illustrations, gamification, streak theatrics, or celebratory noise.
- **Don't** nest cards or stretch phone metrics into a cramped horizontal row.
- **Don't** replace native Material controls with custom lookalikes that lose keyboard, focus, or touch behavior.
- **Don't** use domain colors as decoration or compete with Ledger Green for action hierarchy.
