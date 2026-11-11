# أَطْيَافُ الْقِرَاءَات
# COMPONENT API SPECIFICATION v1.0

**Status:** Approved — Copilot implementation-readiness clarifications incorporated

## Purpose

Define approved UI component interfaces, responsibilities, required data, optional data, interactions, and rendering rules. Flutter widgets must conform to these component contracts.

This document supplements:
- Domain Model v1.0
- Architecture v1.0
- UI MVP Specification v1.0
- UX Governance Document
- Visual Design Specification v1.0
- Component Design Specification v1.0

## General Rules

1. Components consume data; they do not create data.
2. Components display scholarly information; they do not infer scholarly information.
3. Components may hide unavailable sections; they may not fabricate content.
4. Original Arabic remains authoritative.
5. Missing data is displayed honestly.
6. Required fields must exist before rendering.
7. Optional fields render only when available.
8. Verification indicators may only be displayed when verification information is explicitly supplied by approved records. Missing verification data is not equivalent to Verified.
9. Components must not introduce domain entities, hierarchy levels, classifications, or relationships for presentation convenience.

## 1. Variant Card

**Purpose:** Display a Variant summary.

**Used in:** Variant Explorer, Search Results, Related Variants.

**Required inputs:**
- variantId
- surahName
- surahNumber
- ayahNumber
- readingForms[]

**Optional inputs:**
- meaningInsightAvailable
- transmissionAvailable
- referenceAvailable
- variantType
- onTap

**Output action:** onTapVariant(variantId)

**Rules:** Must render without Meaning Insights, References, or Transmission Information. Reading forms remain dominant.

## 2. Variant List Item

**Purpose:** Compact Variant representation.

**Required inputs:**
- variantId
- locationDisplay
- readingForms[]

**Optional inputs:**
- meaningIndicator
- onTap

**Output action:** onTapVariant

## 3. Variant Detail Header

**Purpose:** Provide Variant context.

**Required inputs:**
- variantId
- surahName
- surahNumber
- ayahNumber

**Optional inputs:**
- variantDescription
- variantLocationDescription

**Output action:** None.

**Rules:** Informational only.

## 4. Reading Form Display

**Purpose:** Display VariantReadings.

**Required input:** variantReadings[]; each item contains:
- readingId
- arabicText

**Optional input:** displayOrder.

**Output action:** selectReading(readingId).

**Rules:** No judgment language, ranking, or primary/secondary presentation. Any display ordering must not imply preference or superiority.

## 5. Meaning Insight Card

**Purpose:** Display MeaningInsight records.

**Required inputs:**
- insightId
- category
- content

**Optional inputs:**
- contentType
- attribution
- verificationStatus
- claims[]

**Output actions:** expandInsight; collapseInsight.

**Rules:**
- Render every insight independently.
- Do not merge records or synthesize consensus.
- Display attribution only when supplied; never create placeholder scholars.
- Display verification indicators only when verification information is explicitly supplied by approved records.
- Missing verification data must not produce a Verified badge or equivalent wording.

## 6. Scholarly Claim Block

**Purpose:** Display claim information.

**Required inputs:**
- claimId
- claimText

**Optional inputs:**
- referenceCount
- references[]

**Output action:** openClaimReferences.

**Rules:** Claims and references remain separate entities. Any verification indicator must reflect explicit approved record data; missing verification data is not Verified.

## 7. Reference Item

**Purpose:** Display evidence.

**Required inputs:**
- referenceId
- citationDisplay

**Optional inputs:**
- quotation
- location
- bibliographicData
- verificationStatus (only if an approved record explicitly supplies it)

**Output actions:** expandReference; collapseReference.

**Rules:**
- Inline expansion is preferred.
- Source material remains distinguishable from explanations.
- Do not infer verification, approval, authentication, or authority from missing fields.

## 8. Transmission Section

**Purpose:** Display valid TransmissionAssociations.

**Required input:** transmissionAssociations[].

**Optional input:** expandedState.

**Output actions:** expandTransmission; collapseTransmission.

**Rules:**
- Display only recorded relationships.
- Do not infer pathways.
- Preserve the hierarchy and distinctions represented by the approved Domain Model and Database Schema.
- The component must not create conceptual hierarchy levels for display convenience.

## 9. Transmission Node

**Purpose:** Display a single approved entity or node supplied within a valid transmission relationship.

**Required inputs:**
- id
- name
- type

**Optional input:** description.

**Output action:** onSelectTransmissionNode.

**Allowed Types**

Only transmission types represented by the approved Domain Model and Database Schema may be rendered.

The component must not introduce additional transmission entities, hierarchy levels, classifications, or relationships.

The component renders whatever valid transmission entities are supplied by the approved data-access layer.

Qirāʾah and Wajh may be displayed only if they exist as approved data structures within the governing domain model. Otherwise, they must not appear as component-level entity types.

## 10. Related Variants Section

**Purpose:** Provide additional exploration paths.

**Required input:** relatedVariants[] supplied through approved stored relationships and the approved data layer.

**Optional input:** sectionTitle.

**Output action:** openRelatedVariant.

**Rules:**
- Only surface relationships supported by existing approved records and available through the approved data layer.
- Do not infer thematic similarity, scholarly connections, semantic similarity, or transmission similarity.
- If no supported relationships are available, hide the section rather than fabricate alternatives.

## 11. Search Bar

**Purpose:** Global discovery control.

**Required input:** query.

**Optional input:** placeholder.

**Output actions:** onQueryChanged; onSubmit; onClear.

**Rules:** Preserve entered query.

## 12. Search Result Item

**Purpose:** Represent a search result.

**Required inputs:**
- entityId
- entityType
- title
- location

**Optional inputs:**
- subtitle
- matchedText

**Output action:** openResult.

**Rules:** Variant remains the preferred destination. Non-Variant results must route to a related Variant only when a valid relationship exists.

## 13. Filter Chip

**Purpose:** Represent an active filter.

**Required inputs:**
- filterId
- label
- selected

**Output actions:** toggleFilter; clearFilter.

**Rules:** Only populated, supported filters.

## 14. Section Header

**Purpose:** Orient users.

**Required input:** title.

**Optional inputs:**
- count
- expandable
- expanded

**Output action:** toggleExpanded.

## 15. Expandable Section

**Purpose:** Progressive disclosure.

**Required inputs:**
- title
- content

**Optional input:** initialState.

**Output actions:** expand; collapse.

**Rules:** Visible affordance required. No hidden gestures.

## 16. Empty State

**Purpose:** Truthful absence handling.

**Required inputs:**
- title
- message

**Optional input:** actionLabel.

**Output action:** actionPressed.

**Rules:** Never fabricate scholarly content.

## 17. Error State

**Purpose:** Recoverable failure communication.

**Required input:** message.

**Optional input:** retryAvailable.

**Output action:** retry.

**Rules:** Must differ from empty state.

## 18. Loading State

**Purpose:** Loading feedback.

**Required inputs:** None.

**Output actions:** None.

**Rules:** Prefer skeleton layouts.

## 19. Status Badge

**Purpose:** Display status labels.

**Supported values:**
- Verified
- Provisional
- AI Generated

**Required input:** status.

**Rules:**
- Status must reflect explicitly supplied approved record data.
- Absence of verification information must never be interpreted as Verified.
- Do not infer approved, authenticated, or authoritative status.

## 20. AI Content Block

**Purpose:** Display AI-generated material.

**Required input:** content.

**Optional input:** generationMetadata.

**Output actions:** None.

**Rules:** Must be visually distinct, clearly labeled, and must never resemble verified scholarship.

## 21. Home Orientation Block

**Purpose:** Introduce platform purpose.

**Required inputs:**
- title
- tagline
- missionStatement

**Output actions:** None.

**Rules:** Brief only.

## 22. Explore Variants Action

**Purpose:** Primary application action.

**Required input:** label.

**Output action:** openVariantExplorer.

**Rules:** Highest-priority CTA.

## 23. Recent Variant Block

**Purpose:** Continue prior study session.

**Required inputs:**
- variantId
- displayTitle

**Output action:** openRecentVariant.

**Rules:** Do not render if no reliable local history exists.

## Component Stability Rule

Do not redesign component contracts during Flutter implementation unless:
1. The approved Domain Model requires it; or
2. An approved specification requires it.

Visual refinements are allowed. Architectural drift is not.

## Final Implementation Principle

Widgets are implementation details. Components exist to support:

**Variant → Meaning → Understanding**

If a component does not strengthen that journey, it should not be added to the MVP.
