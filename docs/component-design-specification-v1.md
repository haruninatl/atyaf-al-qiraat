# أَطْيَافُ الْقِرَاءَات
# COMPONENT DESIGN SPECIFICATION v1.0

**Status:** Approved MVP Component Architecture

## Purpose

Defines the reusable UI component library: responsibilities, visual hierarchy, layout behavior, state handling, interaction patterns, and mobile/tablet adaptations.

It supplements UI MVP Specification v1.0, UX Governance Document, and Visual Design Specification v1.0. It does not modify architecture, domain model, database schema, or feature scope.

## 1. Component Philosophy

Components exist to reveal understanding. Users should remember Variants, Meanings, and Evidence—not cards, controls, or UI chrome. Components should recede behind content.

## 2. Primary Component Hierarchy

**Tier 1 — Core Learning Components**
- Variant Card
- Variant Detail Header
- Reading Form Display
- Meaning Insight Card

**Tier 2 — Supporting Scholarly Components**
- Transmission Section
- Reference Section
- Rule Section
- Related Variants Section

**Tier 3 — Supporting Interaction Components**
- Search Field
- Filter Controls
- Expandable Section
- Empty State
- Loading State

## 3. Variant Card

The most important reusable component. Presents a Variant as a meaningful object of exploration.

Structure: Location, Reading Forms, Meaning Indicator, Supporting Metadata.

Visual hierarchy: Reading Forms, Location, Meaning Availability, Metadata.

Example:
- الفاتحة ١:٤
- مَٰلِكِ
- مَلِكِ
- Meaning Insight Available
- Transmission Available

Reading forms dominate. Metadata remains subtle. Avoid excessive badges, dense grids, and database-style presentation.

## 4. Variant List Item

Used in Variant Explorer, Search Results, and Related Variants. A compact Variant Card that supports fast scanning while prioritizing reading forms. Tapping opens Variant Detail.

## 5. Variant Detail Header

Establishes page context. Contents: Surah Name, Surah Number, Ayah Number, Variant Identifier (if available), and Variant Description (if available). Keep it calm; context supports but does not replace the Variant.

## 6. Reading Form Display

Displays VariantReadings using large Arabic, full tashkīl, whitespace, and clear distinction. Do not use red/green comparison, winner/loser styling, or correct/incorrect language. Display readings as parallel attestations.

## 7. Meaning Insight Card

Highest-value educational component. Connects Variant to Understanding.

Visual treatment: additional whitespace, MeaningSurface background, strong heading, comfortable reading width.

Structure: Category, Explanation, Attribution, Verification, Supporting Claims.

Render each MeaningInsight independently. Do not merge records or synthesize consensus. Verification indicators appear only when explicitly supplied by approved records; missing verification data never means Verified. Missing attribution must not produce a placeholder scholar.

## 8. Meaning Insight Empty State

Display:

> No documented Meaning Insight is available for this Variant in the current dataset.
>
> This Variant may still be explored through its reading forms, transmission context, and scholarly references.

Do not imply scholarly absence, scholarly irrelevance, or an incomplete Variant.

## 9. Transmission Section

Displays valid TransmissionAssociations. Use TransmissionSurface, subtle hierarchy, and expandable presentation. Show only recorded relationships; never infer pathways. Preserve distinctions represented by the approved domain model and schema.

## 10. Transmission Node

Reusable component displaying a name, type, and relationship. It renders only valid transmission entities supplied by the approved data-access layer. It must not invent hierarchy levels or entity types.

## 11. Reference Section

Presents claim-level evidence with ReferenceSurface and evidence-oriented presentation.

Structure: Reference Citation, Quotation, Location Information, Bibliographic Detail.

Inline expansion is preferred. Source material must remain distinguishable from explanations.

## 12. Reference Item

Collapsed state: short citation. Expanded state: source, quotation, location, and additional metadata. Keep the user in context and avoid unnecessary page transitions. Verification indicators may appear only when explicitly supplied by approved records.

## 13. Scholarly Claim Block

Displays a claim separately from its evidence.

Structure: Claim → Reference Links.

Never imply evidence supports unrelated claims. Verification indicators may appear only when explicitly supplied by approved records.

## 14. Rule Section

Displays Rule relationships when present. Rules remain secondary, support understanding, and never replace Meaning Insights.

## 15. Related Variants Section

Prevents exploration dead ends. Appears near the bottom of Variant Detail and uses compact Variant Cards.

Only display relationships supported by approved stored relationships available through the approved data layer. If no supported relationships exist, hide the section. Never infer thematic, semantic, scholarly, or transmission relationships.

## 16. Search Bar

Global discovery entry point supporting Arabic search, location search, and identifier search. Includes clear button, persistent query, and immediate access.

## 17. Search Result Item

Structure: Result Type, Location, Reading Forms, Supporting Context. Tapping opens the associated Variant Detail when a valid relationship exists. Variant remains the preferred destination.

## 18. Filter Chip

Refines Explorer results. Only display populated, supported filters. Selected state uses AccentPrimary.

## 19. Section Header

Orients users within scholarly content. Examples: Reading Forms, Meaning Insights, Transmission Context, References. Structure: heading, optional count, and optional expand control.

## 20. Expandable Section

Supports progressive disclosure with Collapsed and Expanded states. Remember state while the page remains active. Use gentle expand/collapse animation and a visible affordance.

## 21. Empty State Component

Structure: title, explanation, and action when applicable. Communicate absence truthfully and calmly; never fabricate scholarly content.

## 22. Error State Component

Structure: problem description and retry action when appropriate. Distinguish errors from no-data states.

## 23. Loading Component

Prefer skeleton loading. Avoid large blocking spinners.

## 24. Status Badge

Supported labels: Verified, Provisional, AI Generated.

Display a status only when explicitly supplied by approved records. Missing status must not be interpreted as Verified. Badges supplement content and must not dominate it.

## 25. AI Content Block

Displays AI-generated material. Must be visually distinct, clearly labeled, and never resemble verified scholarship. Use AIGeneratedSurface.

## 26. Home Primary Action

Explore Variants Button. Primary CTA on Home and highest-priority action emphasis.

## 27. Home Orientation Block

Introduces platform purpose with Name, Tagline, and brief Mission Statement. Keep concise; no onboarding wall.

## 28. Tablet Adaptation

Phones use a single-column reading flow. Tablets use a controlled-width content column and may use an optional two-pane Explorer. Do not create new workflows or expose additional complexity.

## 29. Accessibility

All components support RTL, text scaling, screen readers, contrast requirements, and touch-target standards.

## 30. Component Review Gate

Before approving a component:
1. Does it help users understand a Variant?
2. Does it support Meaning?
3. Does it preserve scholarly integrity?
4. Does it avoid database aesthetics?
5. Is it consistent with Illuminated Discovery?
6. Does it support Variant → Meaning → Understanding?

If not, redesign it.

**Final component anchor:** Components are not the product. Variants are the product. Components guide the student from Variant → Meaning → Understanding.

One Revelation. Many Authentic Readings. Countless Shades of Meaning.
