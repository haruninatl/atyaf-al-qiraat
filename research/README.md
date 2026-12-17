# Research Workspace

This directory holds source-oriented research material used to prepare candidate Qirāʾāt dataset records. It is not application data and is never imported directly into SQLite.

The implementation roadmap assigns research, source extraction, citation work, verification notes, and scholarly review records to this workspace. Approved, structurally valid application packages belong under `data/packages/`.

## Non-negotiable boundary

```
Scholarly sources
    ↓
Research dossier (this directory)
    ↓
Source and claim verification
    ↓
Explicit scholarly review and approval
    ↓
Structured package under data/packages/
    ↓
Automated structural validation
    ↓
Import into the local database
```

- A source being located does not establish that it supports a claim.
- A transcription or translation prepared with AI assistance is provisional until checked against the cited source.
- Structural validation, passing tests, or a successful import do not establish scholarly authenticity or approval.
- Never infer a Qāriʾ, Riwayah, Ṭarīq, Wajh, or reading attribution from another reading, a familiar pattern, or an incomplete citation.
- Preserve disagreement between sources. Record what each source says rather than manufacturing consensus.
- Do not assume that a linguistic or phonological difference produces a distinct semantic implication.
- Keep transmission facts, linguistic observations, tafsīr discussion, educational summaries, and AI-generated explanations distinct.
- Preserve Arabic quotations and tashkīl exactly as printed in the source. Mark omissions, editorial additions, and uncertain readings explicitly.
- Do not copy development-preview fixtures into production packages without a separate source-by-source review.

## Current research inventory

The following candidate studies are present in `research/variants/`. This is a navigation aid, not a claim that the research set is complete or approved. Each dossier remains provisional unless its own verification record explicitly documents scholarly approval.

| Qur'anic location | Candidate reading difference | Dossier |
|---|---|---|
| Al-Fātiḥah 1:4 | مَالِكِ / مَلِكِ | [al-fatihah-1-4-malik.md](variants/al-fatihah-1-4-malik.md) |
| Al-Fātiḥah 1:6 | الصِّرَاطَ / السِّرَاطَ; Ḥamzah's ishmām reports | [al-fatihah-1-6-sirat.md](variants/al-fatihah-1-6-sirat.md) |
| Al-Nisāʾ 4:43 | لَامَسْتُمُ / لَمَسْتُمُ | [al-nisa-4-43-lamastum.md](variants/al-nisa-4-43-lamastum.md) |
| Al-Nisāʾ 4:94 | فَتَبَيَّنُوا / فَتَثَبَّتُوا (two occurrences here; also Al-Ḥujurāt 49:6) | [al-nisa-4-94-fatabayyanu.md](variants/al-nisa-4-94-fatabayyanu.md) |
| Al-Baqarah 2:9 | يُخَادِعُونَ / يَخْدَعُونَ (second occurrence only) | [al-baqarah-2-9-yukhadiun.md](variants/al-baqarah-2-9-yukhadiun.md) |
| Al-Baqarah 2:10 | يَكْذِبُونَ / يُكَذِّبُونَ | [al-baqarah-2-10-yakdhibun.md](variants/al-baqarah-2-10-yakdhibun.md) |
| Al-Baqarah 2:125 | وَاتَّخِذُوا / وَاتَّخَذُوا | [al-baqarah-2-125-ittakhidhu.md](variants/al-baqarah-2-125-ittakhidhu.md) |
| Al-Baqarah 2:132 | وَأَوْصَىٰ / وَوَصَّىٰ | [al-baqarah-2-132-awsa.md](variants/al-baqarah-2-132-awsa.md) |
| Al-Baqarah 2:184 | فِدْيَةُ طَعَامِ / فِدْيَةٌ طَعَامُ; مِسْكِينٍ / مَسَاكِينَ | [al-baqarah-2-184-miskin.md](variants/al-baqarah-2-184-miskin.md) |
| Āl ʿImrān 3:146 | قَاتَلَ / قُتِلَ | [al-imran-3-146-qatala.md](variants/al-imran-3-146-qatala.md) |
| Al-Baqarah 2:222 | يَطْهُرْنَ / يَطَّهَّرْنَ | [al-baqarah-2-222-yathurna.md](variants/al-baqarah-2-222-yathurna.md) |
| Al-Baqarah 2:259 | نُنْشِرُهَا / نُنْشِزُهَا | [al-baqarah-2-259-nunshiru.md](variants/al-baqarah-2-259-nunshiru.md) |
| Al-Baqarah 2:285 | وَكُتُبِهِ / وَكِتَابِهِ | [al-baqarah-2-285-kutub.md](variants/al-baqarah-2-285-kutub.md) |

The development Explorer's Al-Nisāʾ 4:94 preview now has a corresponding provisional research dossier. The dossier records the two occurrences in this verse and the related occurrence in Al-Ḥujurāt 49:6; it remains unapproved and requires print-edition and scholarly verification.

These entries are research candidates only. Their presence in this index does not certify the transcription, attribution, interpretation, or source edition. Check each dossier's specific cautions and evidence before relying on a claim. In particular, do not treat a reader-level attribution as a detailed Riwayah or Ṭarīq assignment.

## Research dossier template

Create one dossier per candidate Variant, or another clearly scoped research unit when a source investigation spans several Variants. Use stable provisional identifiers in research notes; assign or confirm production identifiers through the dataset-maintenance process.

Copy this template into a separate Markdown file:

```markdown
# Research dossier: [provisional identifier]

## Review state
- Research state: unverified
- Scholarly approval: not granted
- Researcher:
- Last updated:
- Related Qur'anic location: Surah / ayah

## Candidate Variant
- Provisional identifier:
- Variant description (Arabic):
- Variant description (English):
- Reading forms (exact Arabic, with tashkīl):
- Notes on orthography or scope:

## Source register
For each source, record:
- Full bibliographic citation:
- Author:
- Work:
- Edition / editor / publisher / publication year:
- Volume / page / chapter / entry:
- Stable URL or repository locator:
- Date accessed:
- Source type and what it can establish:
- Exact Arabic quotation:
- Translation (if supplied):
- Transcription checked against source: yes / no
- Page image or scan checked, where available: yes / no
- Notes on legibility, edition differences, or limitations:

## Transmission evidence
For each attested association, record the source and exact evidence for every level:
- Reading form:
- Qāriʾ:
- Riwayah:
- Ṭarīq:
- Wajh, if relevant:
- Exact source location and quotation:
- What the source explicitly establishes:
- What remains unestablished:

Do not fill a level by inference. Leave it unresolved when the evidence is incomplete.

## Scholarly claims
Create a separate entry for each claim:
- Claim type: transmission fact / linguistic observation / tafsīr discussion / other approved category
- Subject:
- Exact source quotation:
- Source locator:
- Faithful paraphrase:
- Scope and limitations:
- Is this the author's position, a report of another view, or a quotation?
- Does another source differ? Record it separately.

## Meaning analysis
- Does a source explicitly discuss a meaning implication?:
- Exact supporting passage and citation:
- Linguistic basis (if established):
- Tafsīr implication (if established):
- Alternative scholarly explanations:
- If no distinct semantic implication is established, state that clearly.
- Educational summary (kept separate from source wording):
- AI assistance used, if any, and what requires human checking:

## Verification record
- Bibliographic details checked:
- Arabic transcription checked:
- Reading attribution checked:
- Transmission hierarchy checked:
- Claim-to-source links checked:
- Differences between sources recorded:
- Unresolved questions:
- Reviewer:
- Scholarly decision and date:
- Approved production package / release, if one is later created:
```

## Research-state guidance

The labels in individual dossiers are descriptive research notes, not database fields, manifest approval values, or import-engine statuses.

- **Unverified:** material has been collected but has not been checked against its source.
- **Source located:** a potentially relevant source and locator have been identified; support for the claim is not yet confirmed.
- **Transcription checked:** the quotation has been checked against the cited edition or page image; scholarly interpretation may still be unreviewed.
- **Awaiting scholarly review:** the evidence dossier is assembled, but no approval is implied.
- **Approved for dataset:** use only after an explicit decision through the project's scholarly review process. Record who reviewed it, when, and the scope of approval.

A dossier may remain incomplete. Do not fill missing fields with guesses to make it appear ready.

## Promotion to an application dataset

Only after explicit scholarly approval should the relevant records be mapped into the existing JSON package contract described in [../data/README.md](../data/README.md). Preserve stable IDs and claim-level provenance. Run the independent validator, review its output, and retain the research dossier as the traceable working record.

This workspace does not create a new domain entity, database table, approval mechanism, or alternative to the established Variant-centered model.
