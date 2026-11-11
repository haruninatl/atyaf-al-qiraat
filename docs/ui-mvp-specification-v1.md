# أطياف القراءات
## UI MVP Specification v1.0

**Document:** UI MVP Specification v1.0  
**Status:** Approved UI specification — Copilot implementation-readiness clarifications incorporated  
**Scope:** Mobile-first Flutter MVP presentation and interaction design  
**Governing documents:** Domain Model v1.0, Architecture v1.0, Implementation Plan v1.1, Database Schema Specification v1.0 and approved clarifications

---

## 1. Purpose and Design Foundation

This document defines the first user-facing experience for أطياف القراءات. It specifies the screens, navigation, content hierarchy, interaction patterns, search behavior, and visual direction before Flutter UI implementation begins.

It does not redefine the domain model, database schema, ingestion architecture, or scholarly content policy. UI components must consume application data through the established data-access and state-management layers. Scholarly records must not be embedded in presentation widgets.

### 1.1 Product identity

أطياف القراءات is a scholarly exploration environment and Qirāʾāt Knowledge Graph centered on authentic Qur'anic reading Variants. It is not primarily a Qur'an reader, reciter encyclopedia, or Tajwīd trainer.

The experience should communicate:

**One Revelation. Many Authentic Readings. Countless Shades of Meaning.**

Authentic readings are complementary manifestations of the same revelation. The interface must never frame them as competing versions or imply that one canonical reading invalidates another.

### 1.2 Governing experience hierarchy

The experience is organized around:

**Variant**  
↓  
**Meaning**  
↓  
**Understanding**

This is a content and learning hierarchy, not a claim that every Variant has a distinct semantic implication.

- **Variant:** The central object of exploration: an attested difference at a Qur'anic location.
- **Meaning:** The associated linguistic, morphological, syntactic, rhetorical, tafsīr, or educational insights when such material is documented.
- **Understanding:** The student's ability to examine the readings in context, distinguish evidence from explanation, and follow claims to their sources.

Transmission facts, reading forms, rules, references, and personal study material provide context around this hierarchy. They must not displace the Variant as the central object.

### 1.3 Design principles

1. Variant-centered: every primary exploration path leads to a Variant or returns to one.
2. Meaning-aware, not meaning-forcing: show Meaning Insights when available; never manufacture an insight to fill a visual gap.
3. Progressive disclosure: make the essential reading difference immediately understandable, with deeper scholarly detail available on demand.
4. Scholarly separation: distinguish transmission facts, linguistic observations, tafsīr implications, educational summaries, and AI-generated explanations.
5. Traceability: preserve the path from an explanation or claim to its supporting references.
6. Complementary presentation: present canonical readings neutrally and respectfully, without winner/loser, primary/secondary, or correctness-ranking language.
7. Offline-first: core browsing and search must work from locally stored application data.
8. Data-driven presentation: screens adapt to available approved records; no scholarly datasets are hardcoded into UI components.

---

## 2. Home Screen

### 2.1 Purpose

The Home screen is the calm entry point into scholarly exploration. It should orient the student and provide a direct route to the Variant Explorer and search without becoming a dashboard crowded with statistics, news, or unrelated features.

### 2.2 Content hierarchy

Recommended order:

1. **Identity area**
   - Application name: أطياف القراءات.
   - Optional concise English name: Aṭyāf al-Qirāʾāt.
   - Short project statement or tagline: “One Revelation. Many Authentic Readings. Countless Shades of Meaning.”
   - Keep branding compact so study content remains prominent.

2. **Primary search entry**
   - A clearly identifiable search field or search action.
   - Hint text should communicate that the student can search Qur'anic locations, reading forms, or available scholarly records.
   - Search opens the dedicated search experience described in Section 6.

3. **Primary action: Explore Variants**
   - The most visually prominent action on Home.
   - Opens the Variant Explorer.
   - The label should use the domain term “Variants” rather than a generic “Content” or “Library.”

4. **Continue exploring (conditional)**
   - May show the last opened Variant if reliable local history is implemented.
   - Omit this area when no recent Variant exists.
   - Do not create a placeholder recent item or fabricate study history.
   - Recent-history persistence is a supporting enhancement, not an MVP blocker unless already available without new architecture.

5. **Brief orientation**
   - A concise explanation that the platform explores authentic reading differences and the insights they may contribute.
   - Avoid long introductory prose or a tutorial that blocks access to exploration.

### 2.3 Home behavior

- Tapping Explore Variants opens the Variant Explorer.
- Tapping search opens Search.
- Tapping a recent Variant, if present, opens its Variant Detail screen.
- Home must not require an internet connection.
- If no approved Variant records are installed, the Home screen still renders its identity and navigation and clearly explains that the local study dataset is not yet available.

### 2.4 Home exclusions

Do not add to the MVP Home screen:
- Reciter profiles or reciter rankings.
- Audio player or recitation streaming.
- Prayer times, daily reminders, social feeds, or unrelated Islamic utilities.
- AI-generated featured interpretations.
- Unsupported “featured Variant” content.
- Large analytics panels or progress metrics without an approved study requirement.

---

## 3. Variant Explorer

### 3.1 Purpose

The Variant Explorer is the primary browsing interface and the central MVP feature. It presents a browsable collection of Variants and allows a student to identify a difference and open its full scholarly context.

### 3.2 Screen structure

1. **Screen title:** Variants / استكشاف الاختلافات القرائية (final Arabic display label may be refined during copy review).
2. **Search access:** persistent or easily reachable search action.
3. **Result count or context:** show only when meaningful and accurate for the current local result set.
4. **Filter and sort controls:** compact controls that do not dominate the screen.
5. **Variant result list:** vertically scrolling, mobile-friendly cards or rows.

### 3.3 Variant list item

Each list item should prioritize:

- Qur'anic location: Surah and Ayah.
- The Variant's attested reading forms, where available and approved.
- A concise Variant description or category only when present in the record.
- A small, neutral indicator when documented Meaning Insights are available.
- A clear affordance to open the Variant Detail screen.

The Variant is the identity of the list item. Do not turn each reading form, Qāriʾ, or Meaning Insight into a separate top-level Variant card.

Arabic forms should be displayed with their original orthography and tashkīl as stored. Do not substitute normalized search strings for scholarly display text.

### 3.4 Filters and sorting

The MVP should keep filtering modest and only expose filters supported by actual structured data. Candidate filters include:

- Surah / Qur'anic location.
- Variant type, if standardized and populated.
- Availability of documented Meaning Insights.
- Availability of transmission information.

Do not display disabled or speculative filters. Do not invent difficulty levels, semantic categories, authenticity rankings, or completeness indicators.

Default ordering must be deterministic and documented by the implementation. A Qur'anic-location order is the preferred initial default when the required location fields are present. Sorting must not imply scholarly importance or authenticity ranking.

### 3.5 Result behavior

- Selecting a result opens its Variant Detail screen.
- Returning from detail should preserve the previous list position and active filters where practical.
- Empty results caused by filters must offer a clear way to clear filters.
- Loading, database failure, and empty-dataset states must be visually distinct.

### 3.6 Explorer exclusions

The MVP Explorer is not a full graph visualization, transmission network map, or advanced research query builder. Those may be future capabilities, but the initial list must make Variant discovery clear and fast.

---

## 4. Variant Detail Screen

### 4.1 Purpose

Variant Detail is the primary scholarly study screen. It should let a student understand what differs, where it occurs, how the reading forms are transmitted, what documented insights are associated with the difference, and where the supporting evidence can be examined.

The page must not collapse all information into one undifferentiated explanation.

### 4.2 Recommended section order

#### A. Variant identity and Qur'anic context

- Surah name and number.
- Ayah number.
- Relevant Qur'anic context.
- Variant identifier or concise description where useful.
- Location within the Ayah if recorded.

The Variant should be visually identified as the subject of the page. Qur'anic context provides orientation; it does not replace the Variant.

#### B. Reading forms

- Display each associated VariantReading as a distinct attested form.
- Preserve Arabic orthography and tashkīl.
- Present forms neutrally and in a balanced visual arrangement.
- Do not use “correct/incorrect,” “original/alternative,” or ranking language.
- Do not infer a Qāriʾ, Riwayah, or Tariq attribution from the form alone.

Where reading-form attribution is available, show it through the valid TransmissionAssociation relationships. Preserve the distinctions between قِرَاءَة, رِوَايَة, طَرِيق, and وَجْه. Do not flatten them into one generic “reciter” label.

#### C. Transmission context

- Show only recorded and valid associations.
- Present the transmission hierarchy clearly: Qāriʾ → Riwayah → Tariq, connected to the relevant VariantReading through TransmissionAssociation.
- UI components must render only transmission entities and relationships represented by the approved Domain Model and Database Schema. They must not introduce conceptual node types or additional hierarchy levels for presentation convenience.
- A reading form may have multiple valid transmission associations; the UI must support this without duplicating the Variant itself.
- If transmission information is absent, say it is not available in the current dataset. Do not infer missing links.

Transmission facts must remain distinguishable from linguistic and interpretive commentary.

#### D. Meaning Insights

This is the meaning-centered section and must receive clear visual prominence when documented insights exist.

Each insight should show, where available:

- Its category (linguistic, morphological, syntactic, rhetorical, tafsīr, or educational).
- The actual explanation or observation.
- Its content type / scholarly layer: for example, linguistic observation, tafsīr implication, educational summary, or AI-generated explanation.
- Author, scholar, or attribution when recorded.
- Verification status when explicitly supplied by approved records.
- Supporting scholarly claims and their references.

Verification must never be inferred from missing data. Absence of verification information is not equivalent to Verified, approved, authenticated, or authoritative. Missing attribution must not produce placeholder scholars or fabricated attribution.

Important display rules:

- Do not assume every Variant has a distinct semantic implication.
- A phonological, morphological, or syntactic difference must not automatically be described as a difference in meaning.
- If the data records a linguistic observation without a tafsīr implication, label it accordingly.
- If no Meaning Insight exists, display a neutral “No documented meaning insight is available in this dataset” state. Do not generate filler text.
- Multiple scholarly explanations must be displayed as separate perspectives when the records differ. Do not merge them into a synthetic consensus.
- AI-generated content, if ever introduced, must be explicitly labeled and must not visually resemble verified scholarly source material.

#### E. Rules (when available)

- Display related Rules as supporting context.
- Keep Rule distinct from Variant.
- Explain the relationship only to the extent supported by approved records.
- Rules are optional for initial MVP acceptance and must not be used to fill missing Meaning Insights.

#### F. References and scholarly evidence

- Display references associated with the relevant scholarly claims or insights.
- Preserve bibliographic information and source location when available.
- Preserve original Arabic quotations and tashkīl.
- Distinguish source quotation from modern explanation or translation.
- Provide a clear way to inspect citation details.
- Do not imply that a reference supports every claim on the page if it is linked only to a particular claim.

Claim-level provenance is essential. A source list detached from the claims it supports is insufficient when claim-reference relationships are available.

### 4.3 Progressive disclosure

The page should show a readable summary of each section and allow expansion for detail. Examples:

- Expand a transmission association to see its complete hierarchy.
- Expand a Meaning Insight to read the full explanation and its claim-level evidence.
- Expand a reference to inspect citation and quotation details.

Do not hide the existence of important scholarly layers behind obscure gestures. Use visible section headings and clear expand/collapse controls.

#### Related Variants (when supported)

Related Variants may be displayed only when supported by existing approved relationships available through the approved data-access layer. The UI must not infer thematic similarity, scholarly connections, semantic similarity, or transmission similarity. If no supported relationships are available, hide the section.

### 4.4 Detail screen state handling

- If a section has no records, use a section-specific empty state.
- If the Variant exists but some associated data is missing, retain the Variant page and show the missing section state.
- If a referenced record cannot be resolved, do not silently omit it or fabricate a replacement. Surface a non-disruptive data-integrity message suitable for the user.
- A missing Meaning Insight must never be presented as a failed or incomplete Variant.

---

## 5. Navigation Structure

### 5.1 Navigation goals

Navigation must keep Variant exploration one step away while preserving the broader architecture's conceptual areas: Explore, Study, Transmission, and Research.

The MVP must not implement every future subsystem merely because it appears in Architecture v1.0.

### 5.2 Proposed MVP structure

**Home**
- Explore Variants
- Search
- Optional recent Variant

**Explore**
- Variant Explorer
- Variant Detail

**Study**
- MVP entry point to Meaning Insights through Variant Detail.
- Additional Rule or Meaning Theme browsing is deferred unless already supported by approved, populated data and explicitly included in MVP scope.

**Transmission**
- MVP access to transmission context through Variant Detail.
- Standalone Qāriʾ, Riwayah, and Tariq explorer screens are deferred.

**Research**
- MVP access to References and claim-level evidence through Variant Detail.
- Standalone source library, research records, and research workspaces are deferred.

### 5.3 Navigation recommendation

For the first release, use a simple navigation model:

- Home as the entry route.
- Variant Explorer as the primary browse route.
- Search as a global route.
- Variant Detail as a contextual destination opened from Explorer or Search.

The broader Study, Transmission, and Research concepts should initially appear as sections within Variant Detail, not as empty top-level destinations. This preserves the approved architecture without adding navigation destinations that have no complete MVP workflow.

A persistent bottom navigation bar is optional, not mandatory. If used, it should contain only destinations with useful, implemented content. Avoid tabs that lead to placeholder screens. A simple Home/Explore/Search structure is preferable to four empty architectural categories.

### 5.4 Navigation behavior

- Back from Variant Detail returns to the originating Explorer or Search context.
- Back from Search returns to the prior screen.
- Deep links and external navigation are not MVP requirements.
- Navigation state must not require network access.
- No navigation item should imply that a deferred feature is already implemented.

---

## 6. Empty States

Empty states must be informative, calm, and truthful. They must never invent scholarly content or imply that absence of data proves absence of a reading or scholarly discussion.

### 6.1 No local dataset installed

Suggested message:

**No study dataset is available yet.**  
The application is ready, but no approved Variant dataset has been installed on this device.

Action: explain the dataset availability state. Do not present sample Variants as authentic content.

### 6.2 Explorer contains no Variants

Suggested message:

**No Variants are available to explore yet.**  
The current local dataset does not contain any Variant records.

Do not confuse this state with a search/filter returning zero results.

### 6.3 No search results

Suggested message:

**No matching records found.**  
Try a different spelling, Qur'anic location, or search term.

Provide a clear action to edit or clear the query.

### 6.4 No results after filters

Suggested message:

**No Variants match these filters.**  
Clear one or more filters to broaden the results.

Action: Clear filters.

### 6.5 No documented Meaning Insights

Suggested message:

**No documented Meaning Insight is available for this Variant in the current dataset.**

This statement is deliberately limited to the installed dataset. It must not claim that no scholarly meaning discussion exists.

### 6.6 No transmission associations

Suggested message:

**Transmission information is not available in the current dataset for this reading form.**

Do not infer or synthesize an attribution.

### 6.7 No references attached to a claim

Suggested message:

**No supporting reference is currently linked to this claim.**

Do not imply that the claim is verified merely because it is displayed.

### 6.8 Database or loading error

Use a distinct recoverable error state. Explain that the local information could not be loaded and provide a retry action where appropriate. Do not display “no data” when the actual cause is a database error.

---

## 7. Search Experience

### 7.1 Purpose

Search helps students find Variants and navigate to their scholarly context. Search is a global entry point, but results should remain Variant-centered.

### 7.2 MVP searchable fields

Search should support the available, indexed fields from:

- Qur'anic location: Surah and Ayah.
- Variant identifiers and descriptions.
- Original Arabic reading forms.
- Related transmission names and identifiers where available.
- Rule names where available.
- Reference metadata where available.

Search should not promise semantic search over Meaning Themes, morphology, tafsīr topics, or arbitrary source text unless those capabilities are implemented and tested.

### 7.3 Arabic search behavior

- Preserve original Arabic text in the database and in all scholarly displays.
- Search may use a derived normalized representation.
- Normalization must never overwrite original Arabic, tashkīl, orthography, or source quotations.
- Search should be tolerant of common input differences, including optional tashkīl, where the implementation and index support it.
- Any handling of alif forms, hamzah, alif maqṣūrah, tāʾ marbūṭah, or other orthographic variation must be explicit, tested, and documented. Do not apply transformations that collapse meaningful distinctions without review.
- Search results must display the authoritative original text, not the normalized search key.
- Search behavior and FTS5 compatibility must be verified on the supported Android SQLite environment.

### 7.4 Search interaction

- Search field is available from Home and Explorer.
- Query updates should be responsive; avoid excessive database queries for every keystroke.
- Provide a clear-query control.
- Preserve the entered query when opening a result and returning.
- Show a concise result label and relevant location.
- Selecting a Variant result opens Variant Detail.
- If a non-Variant entity is matched, route the user to its related Variant context when a valid relationship exists. Do not create a standalone destination that loses the Variant connection.
- Search results must distinguish result categories clearly when multiple entity types are supported.

### 7.5 Search ordering

Use predictable, explainable ordering. Exact location or exact reading-form matches may rank ahead of partial text matches if implemented consistently. Do not rank by perceived authenticity, importance, or scholarly superiority.

### 7.6 Search exclusions

Not required for MVP:
- AI semantic search.
- Natural-language question answering.
- Internet search.
- Cross-language semantic retrieval.
- Fuzzy matching that produces misleading Arabic matches.
- Search over unapproved research extraction material.

---

## 8. Typography Direction

### 8.1 Goals

Typography must support extended Arabic reading, precise tashkīl, clear scholarly hierarchy, and comfortable use on Android phones and tablets.

### 8.2 Arabic typography

Preferred direction:

- Use a high-quality Arabic Naskh family for Qur'anic and scholarly Arabic.
- Candidate families for evaluation: Noto Naskh Arabic and Amiri.
- Evaluate actual rendering of Qur'anic marks, stacked diacritics, punctuation, line height, and Android fallback behavior before selecting the production font.
- Preserve correct right-to-left shaping and bidirectional behavior.
- Do not artificially stretch Arabic or insert spaces between letters.
- Use adequate line height so tashkīl does not collide with adjacent lines.
- Qur'anic text and original scholarly quotations should be visually distinct from interface labels.

No font family is mandated by this specification until tested against the actual supported devices and text samples.

### 8.3 Latin typography

Use a clean, highly legible sans-serif family for English interface labels, metadata, and explanatory text. Keep Latin typography subordinate to Arabic source material when both appear together.

### 8.4 Hierarchy

Establish a small, consistent type scale for:

- Screen titles.
- Section headings.
- Variant location and identity.
- Arabic reading forms.
- Meaning Insight titles and body text.
- Source quotations.
- Metadata, verification labels, and supporting captions.

Avoid excessive font sizes, decorative type, or too many weights. Use weight and spacing before adding color as a hierarchy mechanism.

### 8.5 Mixed-language presentation

- Arabic content must use RTL direction.
- English explanatory content must use LTR direction.
- Mixed Arabic/English rows must use explicit directional layout so numbers, punctuation, and names do not reorder unpredictably.
- Do not use transliteration as a substitute for original Arabic terminology.
- English glosses may accompany Arabic terms when useful, but must not replace technical distinctions.

---

## 9. Visual Identity Direction

### 9.1 Character

The visual identity should feel:

- Scholarly, calm, and contemplative.
- Refined rather than ornamental.
- Warm and welcoming without becoming casual.
- Rooted in the visual atmosphere of traditional Islamic scholarship without imitating manuscript decoration at the expense of legibility.

### 9.2 Color direction

Use a restrained palette with:

- A deep, low-saturation ink tone for primary text and strong structure.
- A warm neutral background for comfortable reading.
- A muted accent color for selected navigation, links, and interactive emphasis.
- Quiet secondary surfaces to distinguish content sections.
- A limited semantic color set for statuses such as verified, provisional, or AI-generated, only when those statuses exist in the data model.

Exact color values should be selected and checked for contrast during visual design. Do not use color alone to communicate scholarly verification or content type.

Avoid:
- Neon or highly saturated colors.
- Excessive gradients.
- Heavy shadows and glossy surfaces.
- Decorative color coding that implies different readings compete.
- Red/green correctness comparisons.
- Colorful badges on every piece of metadata.

### 9.3 Layout and surfaces

- Favor clean reading surfaces and clear content grouping.
- Use subtle dividers and restrained card treatment.
- Keep Arabic reading forms visually prominent without turning them into competitive scorecards.
- Use consistent spacing and alignment.
- Prefer whitespace and typography over ornamental borders.
- Use icons only when they improve recognition; pair unfamiliar icons with text labels.

### 9.4 Motifs

A subtle geometric or manuscript-inspired motif may be used sparingly in branding or empty-state illustration. It must not reduce contrast, compete with Qur'anic text, or make the interface resemble a decorative Qur'an reader.

### 9.5 Theme support

The initial implementation should establish a coherent light theme. Dark theme may be supported if it can preserve Arabic legibility and contrast without delaying core MVP workflows. Theme support must not alter the scholarly meaning or hierarchy of content.

---

## 10. Mobile-First Interaction Principles

### 10.1 Primary device assumptions

Design first for Android phones, then adapt gracefully to larger Android screens and tablets. Do not simply scale a phone layout across the full tablet width.

### 10.2 Touch interaction

- Provide comfortably sized touch targets, following current Android accessibility guidance.
- Keep primary actions within practical reach.
- Avoid tiny filter chips, dense icon-only toolbars, and hidden gesture-only actions.
- Use visible labels for important navigation and section controls.
- Ensure scrolling and expandable sections do not conflict with one another.

### 10.3 Reading comfort

- Support system font scaling.
- Avoid fixed-height containers around Arabic text.
- Allow long Arabic quotations and English explanations to wrap naturally.
- Keep adequate line spacing and margins.
- Do not truncate source quotations or scholarly explanations without a visible way to expand them.
- Avoid horizontal scrolling for primary scholarly content.

### 10.4 Progressive disclosure

Show the essential information first and make advanced details available through explicit expansion. Do not overload the initial viewport with every transmission route, claim, citation, and metadata field.

Progressive disclosure must not hide:
- The Variant identity.
- The reading forms.
- The fact that a displayed explanation is an interpretation or educational summary.
- Its verification/provenance labels when available.

### 10.5 Feedback and reliability

- Provide clear pressed, selected, loading, empty, and error states.
- Avoid optimistic messages that imply a database action succeeded before it does.
- Preserve scroll position and search/filter context when navigating back.
- All core MVP interactions must function offline.
- Avoid blocking dialogs for ordinary browsing.
- Use confirmation dialogs only for consequential actions; the MVP has no requirement for destructive scholarly-data actions.

### 10.6 Accessibility

- Maintain readable contrast.
- Support Android screen readers with meaningful labels and logical focus order.
- Do not rely on color alone to distinguish verification states or content types.
- Respect system text scaling.
- Ensure Arabic RTL content and English LTR content are announced and navigated coherently.
- Make expandable sections and controls accessible to keyboard and assistive-technology users where supported.

### 10.7 Phone and tablet adaptation

On phones:
- Use a single-column reading flow.
- Keep primary actions and search readily accessible.
- Use expandable sections for dense scholarly detail.

On tablets:
- Use a wider reading column with controlled maximum line length.
- Consider a two-pane Explorer layout only if it improves browsing without making Variant Detail cramped.
- Do not introduce a new domain workflow solely to fill available space.

---

## 11. MVP Screen and Feature Boundaries

### Required for MVP

- Home screen.
- Variant Explorer list.
- Variant Detail screen.
- Navigation between Home, Explorer, Search, and Detail.
- Search over supported local fields.
- Display of available VariantReadings.
- Display of available TransmissionAssociations and their valid hierarchy.
- Display of available Meaning Insights with correct content-type distinctions.
- Display of relevant References and claim-level provenance.
- Truthful empty, loading, and error states.
- Offline operation for all core study workflows.

### Conditional / data-dependent

- Filters, only for populated and supported fields.
- Rules section, when relevant records exist.
- Recent Variant on Home, if local history is available.
- Verification/status labels, only where supported by stored data.
- Detailed source quotations, where supplied and verified.

### Deferred

- Audio playback and recitation recordings.
- Standalone Qāriʾ, Riwayah, and Tariq explorer screens.
- Full Rule Explorer.
- Meaning Theme browser.
- Personal Notes and collections.
- Cloud accounts and synchronization.
- Social or community features.
- AI-generated scholarly interpretations.
- AI semantic search.
- Graph visualization and transmission maps.
- Curriculum, lessons, and progress dashboards.
- Research workspaces and collaborative editing.
- Full Qur'an reading interface.

---

## 12. Scholarly Presentation and Data Integrity Requirements

The UI is a presentation layer. It must not create scholarly facts or repair missing scholarly relationships through inference.

1. Original Arabic text and tashkīl remain authoritative for display.
2. Search normalization is derived data only.
3. VariantReadings remain distinct from Variants.
4. Qirāʾah, Riwayah, Tariq, and Wajh remain technically distinct.
5. Transmission associations must be displayed only through valid stored relationships.
6. Meaning Insights are optional and may contain multiple scholarly perspectives.
7. A phonological, morphological, or syntactic difference is not automatically a semantic implication.
8. Scholarly claims and their references must retain their specific relationships.
9. Source quotations, scholarly analysis, educational summaries, and AI-generated explanations must be visually and textually distinguishable.
10. Verification labels must reflect stored verification data; the UI must not independently assign scholarly approval.
11. Missing records must be described as missing from the current dataset, not absent from the scholarly tradition.
12. No UI component may hardcode a scholarly dataset or invent fallback readings, attributions, or citations.

---

## 13. Acceptance Criteria

The UI MVP specification is considered successfully implemented when a student can:

1. Open Home and understand the purpose of the platform.
2. Navigate directly to the Variant Explorer.
3. Browse locally stored Variants in a predictable list.
4. Search supported local data and open a relevant Variant.
5. Open a Variant Detail page and identify its Qur'anic location.
6. Examine each available reading form without competitive or hierarchical framing.
7. Inspect the valid transmission context for a reading form.
8. Read available Meaning Insights while distinguishing linguistic observations, tafsīr implications, educational summaries, and AI-generated material.
9. Follow a scholarly claim to its supporting reference where the relationship is recorded.
10. Understand when an insight, transmission association, or reference is not present in the current dataset.
11. Use core browsing and search while offline.
12. Read Arabic text with correct RTL behavior, tashkīl, and comfortable typography on supported Android screen sizes.

Implementation verification should include:
- Widget tests for primary navigation and screen states.
- Tests for empty and error states.
- Tests that the UI does not fabricate missing Meaning Insights or transmission data.
- Tests for Arabic RTL rendering and mixed Arabic/English layout where practical.
- Search tests for supported Arabic normalization behavior.
- Phone and tablet layout checks.
- Accessibility checks for touch targets, semantics, contrast, and text scaling.

---

## 14. Design Decisions and Review Resolution

The following UI decisions were reviewed with Copilot and approved as the MVP design baseline. They do not change the approved domain architecture:

1. Use Home, Variant Explorer, Search, and Variant Detail as the complete MVP navigation destinations.
2. Present Study, Transmission, and Research as sections within Variant Detail initially, rather than empty top-level tabs.
3. Use a restrained, warm-neutral and low-saturation visual identity, with final color tokens selected during visual design.
4. Evaluate Noto Naskh Arabic and Amiri against actual Qur'anic and scholarly text before choosing the production Arabic font.
5. Keep filters limited to fields supported by populated, approved data.
6. Defer recent-history UI if it requires new persistence or distracts from the core Variant workflow.

These decisions have been reviewed. The three required implementation clarifications are recorded in `docs/ui-implementation-readiness-v1.md` and incorporated into this specification and `docs/component-api-specification-v1.md`. The UI package is implementation-ready. Any future change must remain consistent with Domain Model v1.0, Architecture v1.0, and Implementation Plan v1.1.

---

## 15. Experience Anchor

The application must consistently guide the student through:

**Variant**  
↓  
**Meaning**  
↓  
**Understanding**

The student first sees the authentic difference being studied. The student then examines the documented linguistic and interpretive insights associated with it, where available. Finally, the student can distinguish evidence from explanation and trace scholarly claims to their sources.

**One Revelation. Many Authentic Readings. Countless Shades of Meaning.**
