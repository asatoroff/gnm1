# UI design system

## Experience goals

The interface should feel like a modern reference and learning product: calm, structured, readable, and content-first. It should not imitate a social feed or a clinical dashboard.

## Interaction principles

- One clear primary action per screen.
- Persistent navigation between five top-level sections.
- Learning content remains readable on narrow screens and enlarged text sizes.
- Progress is explicit; placeholder content is never presented as completed.
- Medical evidence status is communicated with text and iconography, never color alone.
- Destructive actions require confirmation or undo.

## Foundations

Color uses a muted blue Material 3 ColorScheme. Semantic evidence labels combine text, iconography, and color. Light and dark themes are supported.

Typography uses the Material 3 type scale and supports Android system text scaling. Long-form content prioritizes readable line length and paragraph spacing.

Spacing follows a consistent 4/8/12/16/20/24/32 logical-pixel rhythm. Cards use consistent insets and rounded corners.

Icons use Material symbols with accessible tooltips/semantics. Scientific diagrams require source attribution and meaningful text alternatives.

## Components

- AppShell: persistent five-section navigation.
- SectionScaffold: shared long-form section layout.
- AppTheme: centralized light/dark Material 3 themes.
- CourseCard, EvidenceBadge, SourceCitation, ProgressIndicator: planned reusable components.

## Accessibility

- TalkBack labels and semantic values for controls.
- No color-only status communication.
- Dynamic text scaling and responsive reflow.
- Minimum 48dp touch targets where practical.
- Logical focus order and reduced nonessential motion.
