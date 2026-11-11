# أَطْيَافُ الْقِرَاءَات
# VISUAL DESIGN SPECIFICATION v1.0

**Status:** Approved Design Direction

## Purpose

This document defines the visual language, aesthetic rules, color system, typography hierarchy, spacing model, motion behavior, and presentation standards for the Aṭyāf al-Qirāʾāt MVP.

It supplements the Domain Model v1.0, Architecture v1.0, Database Schema v1.0, Implementation Plan v1.1, UI MVP Specification v1.0, and UX Governance Document. It does not alter domain architecture, database structure, scholarly content model, or MVP feature scope.

## 1. Visual Purpose

The visual system supports **Variant → Meaning → Understanding**. It should feel like discovery, reflection, illumination, and scholarship—not a spreadsheet, enterprise software, database administration tool, social media, or gaming application.

Beauty serves understanding and must never compete with content.

## 2. Emotional Character

**Approved personality: Illuminated Discovery.**

The experience should feel calm, spacious, thoughtful, refined, trustworthy, scholarly, and contemporary.

The user should feel: “I am uncovering another shade of the Qur'an,” not “I am comparing competing versions.”

## 3. Visual Metaphors

Preferred concepts: light, illumination, layers, reflection, discovery, depth, gradual revelation, and scholarly exploration.

Communicate: one source, multiple perspectives, deeper understanding.

## 4. Spectrum Guidance

Avoid rainbow graphics/logos/gradients, seven-band color systems, and high-saturation spectral effects.

Prefer layered light, diffused illumination, soft depth, atmospheric color shifts, subtle translucency, and gentle tonal transitions.

**Guiding principle: Visualize the refraction of meaning, not the refraction of color.**

## 5. Color Philosophy

Color supports orientation. Typography supports hierarchy. Arabic carries focus.

Rely primarily on typography, spacing, layout, and reading comfort. Color must never imply correct versus incorrect, better versus worse, primary versus secondary readings, or scholarly superiority.

The Qur'anic text remains the primary visual focal point. Meaning, Transmission, and References may have subtle visual identities for orientation, not competition.

## 6. Color System

Widgets consume semantic design tokens rather than hardcoded color values.

### Light Theme Tokens

| Token | Value | Use |
|---|---|---|
| BackgroundPrimary | #F7F3EB | Soft parchment, primary background |
| BackgroundSecondary | #F1ECE2 | Secondary reading surfaces |
| BackgroundElevated | #FFFFFF | Elevated cards and emphasis |
| TextPrimary | #1F2933 | Primary scholarly ink |
| TextSecondary | #52606D | Supporting information |
| TextMuted | #7B8794 | Low-priority metadata |
| AccentPrimary | #1F5F5B | Selection, links, primary actions, navigation |
| AccentSoft | #DCECEA | Selected backgrounds and highlights |
| AccentHover | #184B47 | Pressed and hover state |
| MeaningPrimary | #5A4E7C | Muted contemplative amethyst |
| MeaningSurface | #F3F0F8 | Meaning Insight surface |
| TransmissionPrimary | #496A81 | Muted scholarly blue |
| TransmissionSurface | #EEF4F8 | Transmission surface |
| ReferencePrimary | #6B5B4B | Warm archival brown |
| ReferenceSurface | #F8F5F0 | Reference expansion surface |
| Verified | #2E6B45 | Verified status, only when supported by data |
| VerifiedSurface | #EAF5EE | Verified status surface |
| Provisional | #8A6B24 | Provisional status, only when supported |
| ProvisionalSurface | #F9F3E4 | Provisional status surface |
| AIGenerated | #6A4C93 | AI-generated status, explicitly labeled |
| AIGeneratedSurface | #F4EFFA | AI-generated content surface |
| Warning | #B26A00 | Warning |
| WarningSurface | #FFF5E5 | Warning surface |
| Error | #A33A3A | Error |
| ErrorSurface | #FDEEEE | Error surface |
| DividerSubtle | #E4DED3 | Subtle dividers |
| DividerStrong | #D5CFC3 | Strong dividers |
| FocusRing | #1F5F5B | Accessible keyboard focus |

## 7. Palette Direction and Usage

The palette evokes ink, parchment, quiet illumination, manuscript margins, and scholarly reading environments: warm and reflective rather than cold and technical.

Meaning may use MeaningPrimary/MeaningSurface; Transmission may use TransmissionPrimary/TransmissionSurface; References may use ReferencePrimary/ReferenceSurface. These colors remain subtle and are not the primary navigation mechanism.

Reject red-versus-green comparisons, traffic-light interfaces, rainbow gradients, saturated spectrum graphics, multi-color metadata badges, highly saturated dashboard cards, color-coded rankings, and competing reading colors.

**Visual identity principle:** Illumination through understanding, not understanding through color. The student should remember the Variant, not the palette.

## 8. Surface Design

Keep the application mostly flat. Use minimal elevation and shadows, clean reading surfaces, and typography before decoration. Cards separate content; they do not dominate it.

## 9. Borders and Dividers

Prefer subtle dividers, soft borders, and light separation. Avoid heavy strokes, thick outlines, and decorative frames.

## 10. Typography Philosophy

Typography is the primary visual system. It carries hierarchy, emphasis, and beauty. Avoid solving hierarchy through excessive color.

## 11. Arabic Typography

Evaluate Amiri and Noto Naskh Arabic against real texts before selecting a production font. Test tashkīl quality, Qur'anic mark rendering, Android rendering, legibility, line-height behavior, and mixed Arabic-English layouts.

## 12. Arabic Hierarchy

1. **Qur'anic Text:** largest presentation, most whitespace, highest importance.
2. **Reading Forms:** large and highly legible; primary focus on Variant screens.
3. **Scholarly Arabic:** references, quotations, commentary.
4. **Interface Arabic:** labels, navigation, metadata.

## 13. Latin Typography

Use a clean sans-serif. Latin supports Arabic and does not compete with it. Avoid decorative display fonts.

## 14. Type Scale

Maintain a small disciplined scale: screen title, section title, Variant identity, reading form, body text, citation text, and metadata. Avoid excessive font variations.

## 15. Spacing

Whitespace is a feature. Use a consistent spacing scale, generous vertical rhythm, and comfortable reading columns. Do not fill every area.

## 16. Reading Comfort

Optimize for long reading sessions. Support font scaling, RTL text, long quotations, and large Arabic passages. Never place Qur'anic text in cramped containers; avoid horizontal scrolling.

## 17. Card Design

Cards organize information; they do not define it. The user should remember the Variant, not the card. Keep cards restrained.

## 18. Variant Card Priority

1. Reading Forms
2. Qur'anic Location
3. Meaning Availability
4. Supporting Metadata

The eye should immediately find the reading difference while retaining clear location context.

## 19. Meaning Insight Design

Meaning Insights receive emphasis through space, typography, reading comfort, and calm emphasis—not bright colors. Meaning sections should feel contemplative.

## 20. Transmission Design

Transmission remains scholarly infrastructure: clear, structured, readable, and visually subordinate to Meaning Insights.

## 21. Reference Design

References should feel evidential, not decorative or cluttered. Inline expansion is preferred. Source material remains distinguishable from explanations.

## 22. Empty States

Empty states should be calm, honest, and scholarly. Avoid alert styling, failure styling, and alarm language. Absence of data is not necessarily an error.

## 23. Loading States

Prefer unobtrusive skeleton layouts and subtle placeholders. Avoid full-screen interruptions and excessive spinner usage.

## 24. Iconography

Icons support recognition but do not lead hierarchy. Use sparingly; prioritize text and pair unfamiliar icons with labels.

## 25. Motion Philosophy

Motion communicates discovery and must not feel playful or distracting. It should suggest revelation rather than animation.

## 26. Approved Motion

Fade, cross-fade, gentle reveal, expand/collapse, and layer emergence. Motion is calm and intentional.

## 27. Rejected Motion

Avoid bounce, spring-heavy interactions, flashing effects, sliding everything, and gamified transitions.

## 28. Tablet Design

Do not stretch phone layouts. Maintain controlled reading widths and visual focus. Additional space should improve readability, not introduce complexity.

## 29. Dark Theme

Light theme is primary. Dark theme is optional; if implemented, preserve Arabic readability, hierarchy, and scholarly tone. It must not delay MVP completion.

## 30. Final Visual Review Gate

Before approving a visual design, ask:
1. Does the Variant remain dominant?
2. Does typography carry hierarchy?
3. Does the screen feel calm?
4. Does it avoid database aesthetics?
5. Does it support contemplation?
6. Does it guide the user toward Meaning?
7. Does it communicate trustworthiness?
8. Does it feel like uncovering another shade of the Qur'an?

**Final visual anchor:** Arabic carries focus. Typography carries hierarchy. Color carries orientation. The interface resembles a scholarly reading environment illuminated by discovery.

**Variant → Meaning → Understanding**

One Revelation. Many Authentic Readings. Countless Shades of Meaning.
