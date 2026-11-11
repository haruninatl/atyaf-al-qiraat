# AṬYĀF AL-QIRĀʾĀT
# FINAL UX GOVERNANCE DOCUMENT
# FOR UI DESIGN AND FLUTTER IMPLEMENTATION

**Status:** Approved

This document supplements:
- Domain Model v1.0
- Architecture v1.0
- Database Schema v1.0
- Implementation Plan v1.1
- UI MVP Specification v1.0

This document does not modify architecture, domain model, database design, scholarly policies, or implementation plans. It establishes final UX decisions and design constraints.

## Project Identity

**Name:** أطياف القراءات (Aṭyāf al-Qirāʾāt)

**Tagline:** One Revelation. Many Authentic Readings. Countless Shades of Meaning.

## Core Experience

The application is a Qirāʾāt Knowledge Graph, not primarily a Qur'an reader, reciter encyclopedia, or Tajwīd trainer.

Students should feel: “I am uncovering another shade of the Qur'an.”

Students should not feel that they are comparing competing versions or browsing a database.

## Primary Experience Hierarchy

**Variant → Meaning → Understanding**

Every major screen, workflow, and feature must reinforce this hierarchy.

## Emotional Design Direction

**Approved personality: Illuminated Discovery.**

Desired qualities:
- Scholarly
- Reflective
- Calm
- Elegant
- Trustworthy
- Warm
- Contemplative

**Rejected direction: Scholarly Archive.** The application must not feel like enterprise software, database software, or manuscript catalog software.

## Variant Is the Center

The Variant is the central object of exploration. The UI must never become reciter-centered, transmission-centered, reference-centered, or search-centered. Every major workflow should begin, return to, or terminate at a Variant.

## Variant Card Specification

The Variant Card is the most important reusable component.

Structure:
1. Qur'anic location (for example, الفاتحة ١:٤ / Al-Fātiḥah 1:4).
2. Reading forms, as the dominant visual element (for example, مَٰلِكِ and مَلِكِ).
3. Meaning indicator, only when approved data exists (Meaning Insight Available, Linguistic Observation Available, or Tafsīr Discussion Available).
4. Supporting metadata, such as Variant Type, Transmission Available, and References Available.

Do not generate or infer summaries. Metadata remains visually subordinate.

## Variant Detail Philosophy

Variant Detail is the heart of the application. The student should be able to answer:
- What changed?
- How is it read?
- Who transmitted it?
- Why does it matter?
- What insight does it contribute?
- What sources discuss it?

The experience must not overwhelm the student.

## Meaning Insight Visual Identity

Meaning Insights receive distinct visual emphasis through whitespace, stronger hierarchy, comfortable reading width, and calm presentation.

Meaning should feel contemplative. Transmission should feel informational. References should feel evidential.

## Missing Meaning Insights

Use this wording:

> No documented Meaning Insight is available for this Variant in the current dataset.
>
> This Variant may still be explored through its reading forms, transmission context, and scholarly references.

Do not use “No Data,” “Missing,” or “Unavailable.” Absence of an insight must never diminish the importance of a Variant.

## Related Variants

Related Variants are approved to prevent exploration dead ends. Possible relationships include other Variants in the same verse, related Variant locations, shared thematic relationships, and shared transmission context.

**Implementation constraint:** Only display relationships supported by actual stored data and exposed through the approved data layer. Do not infer scholarly relationships.

## Reference Interaction Model

Inline expansion is preferred. Students should inspect citations, quotations, and source locations without leaving context. Separate reference pages are secondary.

## Evidence Hierarchy

The UI must clearly distinguish:
1. Observation — recorded scholarly observation.
2. Interpretation — scholarly explanation or implication.
3. Educational Summary — student-focused explanation.
4. AI-Generated Explanation — explicitly labeled, visually distinct, and never resembling verified scholarly material.
5. Supporting References — evidence supporting claims.

Users must understand what is data, interpretation, summary, AI, and evidence.

## Visual Identity

Approved concepts: illumination, layering, discovery, reflection, depth, and unfolding understanding.

Avoid rainbow branding, rainbow motifs, saturated spectral graphics, multi-band spectrum imagery, and color systems implying competition.

Prefer refracted light, layered light, subtle translucency, illumination, gradual revelation, and depth.

Guiding principle: **Visualize the refraction of meaning, not the refraction of color.**

## Typography

Maintain three separate Arabic presentation styles:
1. Qur'anic text — largest emphasis, most whitespace, primary focus.
2. Scholarly Arabic — sources, references, and quotations.
3. Interface Arabic — labels, navigation, and supporting metadata.

Do not use one Arabic style for every purpose.

## Navigation Philosophy

MVP destinations:
- Home
- Variant Explorer
- Search
- Variant Detail

Study, Transmission, and Research initially exist as sections within Variant Detail. Do not add top-level destinations without complete workflows.

## Anti-Patterns

Never:
- Rank qirāʾāt.
- Present one canonical reading as superior.
- Create meaning when none is recorded.
- Merge differing scholarly opinions into synthetic consensus.
- Use red-versus-green comparison patterns.
- Present readings as competitors.
- Turn the application into a Qur'an reader or reciter directory.
- Expose raw database structures.
- Create dashboard-heavy experiences.
- Adopt enterprise software aesthetics.
- Let metadata dominate reading forms.
- Add decoration that competes with Qur'anic text.

## Final Design Review Gate

Every screen, component, interaction, and visual treatment must pass:
1. Can the user immediately identify the Variant?
2. Can the user understand what changed?
3. Can the user discover why it matters?
4. Can the user distinguish evidence from explanation?
5. Does the experience feel like uncovering another shade of the Qur'an?

If any answer is no, revise the design.

## Final Experience Anchor

The student first encounters the Variant, then explores documented observations, explanations, and scholarly perspectives, and can trace claims to evidence.

**Variant → Meaning → Understanding**

One Revelation. Many Authentic Readings. Countless Shades of Meaning.
