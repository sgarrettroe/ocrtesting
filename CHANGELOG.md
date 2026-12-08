# Changelog

All notable changes to this project will be documented in this file
starting 2026-09-23.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/) (pre-1.0:
a breaking change bumps the minor version).

## [Unreleased]

## [1.0.0] - 2026-12-07

### Added
- **Improved documentation** of the splitter process and config files.
- **Page-count check moved to upload time** instead of waiting until
  Scan is clicked — catches a wrong page count (missing/extra page, or
  the wrong PDF) immediately.
- **Added a persistent "Clear / Start Over" button** that resets the
  entire wizard back to its initial state without needing a page
  reload.

### Added
- **Rewrote `README.md`** with an accurate project description, real
  workflow, repository layout, and local docs-build instructions
  (cross-checked against the actual CI workflow). Previously just two
  links followed by exploratory notes from an earlier, superseded
  OCR approach — nothing describing the current QR-code-based
  splitter. Those earlier notes are preserved under a "Historical
  notes" heading rather than deleted.
- **Validation for duplicate assessment IDs after normalization** —
  the analogous check already existed for `sections`; a capitalization
  or whitespace typo in `assessment_list` (e.g. `"Assessment 5.1a"` vs
  `"assessment 5.1a"`) would otherwise silently collide, with QR
  matches for that ID always routing to whichever entry was processed
  last.
- **`"__skip__"` is now rejected as a section label** — it's the
  internal sentinel for an excluded QR page, a different namespace
  from section labels that doesn't actually collide with anything
  functionally, but allowing it produces a confusing output filename.

### Fixed
- **"Clear / Start Over" now also clears the PDF upload status
  message** — it cleared every other status area but this one was
  missed.
- **Page-count mismatch message now states the actual number of extra
  or missing pages** (via modulo arithmetic) instead of just saying
  the two numbers aren't divisible — e.g. "2 extra pages beyond 2
  complete packets, or 12 pages short of 3 complete packets," since
  the tool can't know which actually happened, only the user's own
  count of students can resolve that.
- **Fixed the real root cause of PDF drag-drop/browse doing nothing at
  all** (the previous fix addressed a related but different gap, not
  this one — confirmed via the actual browser console trace).
  `clearDownstreamUI` wiped `scan-progress`'s `innerHTML`, which
  destroyed its real child `scan-log` permanently; the very next line
  then crashed trying to use that now-nonexistent element, before
  `loadPDF` ever got far enough to read the file. `scan-progress` is
  now only hidden, never wiped — it's a static container, not a
  regenerated one.
- **Fixed a real silent-failure bug: PDF drag-drop/browse could do
  nothing at all, with no error shown.** `configData.sequence.length`
  was read before any try/catch inside an `async` upload handler; if
  `configData` was ever `null` (no config loaded yet, or after Clear/
  Start Over), this threw as an invisible unhandled promise rejection.
  Now shows a clear message instead, and the whole handler is wrapped
  so any future unexpected error surfaces visibly rather than silently.

### Changed
- **Dropping a new PDF now clears all previous scan/validation/
  download results** instead of leaving them on screen, where they
  could be mistaken for results belonging to the new file.
- **Download completion message now includes the actual filename**
  instead of a generic "ZIP file saved."
- **Section selection in the review gallery is now radio buttons
  instead of a dropdown** — one click instead of two. The QR-page
  override panel's dropdown is unchanged, since it has many possible
  values where a dropdown remains the right control.

## [0.15.0] - 2026-12-06

### Added
- **Added `5.1a_template.tex`, the first assessment-template with class
  section bubbles (Phase 1 of the section-splitting feature).** A
  dedicated template, separate from the shared `qrcode_assessment_template.tex`,
  used only for the always-first assessment in a student packet. Adds two
  filled-circle "bubbles" (12pt diameter, 0.8pt stroke) beneath the
  Name/Peoplesoft fields, first page only, for students to mark their
  class section (11am / 4pm). A fully filled bubble gives a much stronger
  darkness signal for later automated detection than a checkmark or X
  would. Confirmed working with real content against production margins.

- **Added optional `sections` config key to the Assessment Splitter app
  (Phase 2 of the section-splitting feature).** A YAML config can now
  list class-section labels (`sections: ['11am', '4pm']`), order
  significant — it matches the physical left-to-right order of the
  section bubbles on the printed page. Presence of the key is the sole
  toggle for the feature: absent or explicit `null` behaves exactly as
  before, with zero regression (confirmed against the real example
  config file, not just synthetic tests). Validated as a non-empty list
  with no duplicate labels after normalization. Detection, validation,
  and output changes that actually use this config come in later phases
  — this only parses and previews it.

- **Added per-packet section-bubble detection to the Assessment Splitter
  app (Phase 3 of the section-splitting feature).** When `sections` is
  configured, each student packet's first page is checked for a filled
  section bubble: exactly one filled bubble resolves that packet's
  section; zero or multiple requires manual correction (no "optional"
  fallback once sections are enabled — consistent with how QR failures
  are already handled). Calibrated and verified against 4 real scanned
  samples (clear fill, light scribble, X mark, no mark), including
  catching and fixing a real bug found only against real scans: sampling
  all the way to the bubble's printed ring let the ring's own stroke
  thickness erode the detection margin, fixed by sampling strictly
  inside it. Verified by running the exact deployed code (not a
  reimplementation) against all 4 samples via a Node+canvas harness.

- **Fixed a section-bubble layout fragility in `5.1a_template.tex`
  (Phase 1 amendment): every bubble after the first had a position that
  depended on the rendered width of every label before it.** Renaming a
  label (e.g. `"4pm"` to `"4:00pm"`) would have silently moved that
  bubble out from under its hardcoded detection coordinate — same root
  cause as the earlier QR position-drift bug, now fixed the same way:
  each bubble+label pair sits in a fixed-width slot instead of natural
  text flow, so its position depends only on slot index, not label
  content. `sections[0]`'s detection coordinate is unaffected and stays
  real-scan-validated; `sections[1]`'s is a reasoned provisional
  estimate pending confirmation against a new real scan of the updated
  template (see `SECTION_FEATURE_PLAN.md`).

- **Confirmed both bubble detection coordinates against a real scan of
  the updated template, correcting a wrong assumption in the process.**
  `sections[0]` was assumed unaffected by the Phase 1 amendment and left
  at its old value (0.765); a real scan showed it needed to move to
  0.727. The template reasoning for "unaffected" was correct, but the
  actual cause of any drift was page-size variance between separate
  scan batches, not label text — an absolute-fraction baseline isn't as
  portable across scan sessions as assumed. The *gap* between bubbles,
  separately estimated via `zref-savepos`, did transfer correctly
  (predicted 0.097, measured 0.097). Final coordinates verified with
  the exact deployed detection code: a clean 0.003 vs. 0.990 separation
  on the test sample.

- **Corrected the mechanism explanation for the above: it isn't about
  page-size portability, it's that the right header slot is
  right-aligned.** `\shortstack[r]{...}` anchors the Section line's
  right edge to the box width (set by the Name/Peoplesoft line), so the
  LAST bubble slot sits a fixed distance from that anchor and is the
  stable one — every EARLIER slot absorbs any change in the Section
  line's total width as shifting left padding. `sections[0]` is the
  most exposed slot to future template changes, not the least. Matters
  for any future section-count change: assume every slot except the
  last can shift, not just a newly-added one.

- **Extended validation and added packet-level override UI for class
  sections (Phase 4 of the section-splitting feature).** When
  `sections` is configured, the validation table now shows expected vs.
  detected counts per `(assessment ID, section)` pair instead of just
  per assessment ID. Packets with no clear section get their own
  override row — packet thumbnail, forced dropdown of the configured
  labels, deliberately **no skip option**, since a section is mandatory
  once the feature is on. Unresolved packets hard-block validation
  entirely (no table, no bypass) until fixed; this is distinct from the
  existing page-count-mismatch "proceed anyway" path, which still works
  once every packet has resolved. Tested by running the exact extracted
  functions against a hand-built DOM stub (no `jsdom` in-sandbox) — 9
  cases covering the regression path, correct per-section arithmetic,
  the hard block and its unbypassability, and two full override-to-
  validation end-to-end flows.

### Fixed
- **Default tag version** Change fallback tag value to 0.0.0

- **CHANGELOG.md style** Remove "v" in previous changelog entry.

- **Added the two example files that `splitter.rst` downloads link to.**
  `docs/source/_extra/splitter/examples/assessments_2026-04-27.yaml` and
  `qrcode_assessment_template.tex` did not exist, so both `:download:`
  links in the Assessment Splitter doc page 404'd.

- **Fixed QR code position drift between page 1 and subsequent pages, in
  both `qrcode_assessment_template.tex` and the new `5.1a_template.tex`.**
  The QR had been moved to a different header slot on page 2+, putting it
  in a visually different spot than page 1.

- **Added per-section zip output (Phase 5 of the section-splitting
  feature).** When `sections` is configured, downloaded PDFs now nest
  into per-section subfolders (`11am/Assessment5.1a_scan.pdf`,
  `4pm/Assessment5.1a_scan.pdf`, ...) instead of a flat list. Without
  `sections`, output is unchanged. Tested with real `pdf-lib` and
  `JSZip` (not mocks): built an actual test PDF, ran the real
  split+zip, reopened the result, and verified exact folder/file paths
  and per-file page counts — plus the no-`sections` regression case the
  same way, confirming zero behavior change for existing users.

- **Added alignment correction for section-bubble detection, using QR
  codes already being decoded as reference points.** Fixes bubble
  detection landing visibly off-target on documents from a different
  rendering pipeline than the one `BUBBLE_POSITIONS` was calibrated
  against (e.g. a digitally-filled PDF, no print/scan step) — a pure
  translation offset, same spacing/angle. Y-axis corrected from the top
  QR; X-axis corrected from the bottom-right footer QR specifically
  (not the top QR), because the bubbles and that QR are both
  right-anchored (`\shortstack[r]`) while the top QR is left-anchored
  and wouldn't predict horizontal drift. Each axis corrects
  independently; a missing reference just skips correction on that
  axis, falling through to the existing manual override UI if
  detection still fails. Verified with a controlled known-pixel-shift
  test: without correction a genuinely-marked bubble read as low as
  0.000 dark-fraction (would misclassify as unmarked); with correction,
  0.988 every time.

- **Fixed `THUMB_RIGHT_CROP.y0` being silently ignored** — found while
  manually tuning the thumbnail crop window. The crop/draw code
  hardcoded the source `y` offset to `0` and computed height from `y1`
  alone, ignoring `y0` entirely; `thumbPoint` itself was already
  written generically and needed no change. `y0` now actually shifts
  the crop window, set to `0.025`.

- **Added and documented `unzip_all_flat.command`**, a double-click
  Finder utility that recursively flattens every `*_split.zip` under a
  folder directly into wherever it's already sitting — working around
  macOS Archive Utility's own wrapper-folder behavior, which the app's
  flat-filename fix (below) doesn't control. Linked from a new
  "Flattening downloaded zips" section in the splitter docs.

- **Flattened per-section zip output — section in the filename, not a
  folder.** Real multi-session usage showed the per-section folder
  colliding every time multiple scan sessions' zips were unzipped into
  the same destination (each session scans one section already, so
  every zip had the same folder name), forcing a manual merge step
  after every unzip. Files are already uniquely named (assessment ID +
  original scan filename); the section is now prefixed onto that name
  instead, with no folder to ever collide.

- **Shrunk the override-panel thumbnails back down for readability**,
  now that the alignment fixes above mean the overlays no longer need
  as much margin to look trustworthy. At a fixed display width, less
  margin means the real content renders larger — tested against real
  data to confirm nothing clips. Purely a display change; the
  underlying QR search region is untouched, since locating a drifted
  QR is still a different problem than correcting it precisely once
  found.

- **Fixed a systematic rightward bias in the 4pm bubble's calibrated
  position**, confirmed in real production use after the alignment
  transform fix above: slot 0 landed very accurately, slot 1
  consistently ~50% off in the same direction. Root-caused by
  re-examining the original calibration images: both of that slot's
  calibration samples show the adjacent "4pm" text bleeding into the
  measurement window, pulling the computed position rightward.
  Shifted left by one full bubble radius. Multiple students' detection
  margins improved after the fix, not just the one originally
  reported, which is good evidence this was a real systematic bias
  rather than a one-page coincidence.

- **Fixed a real false negative in section-bubble detection using a
  full two-point similarity transform**, correcting an earlier
  mischaracterization of this as irreducible per-sheet noise — it was a
  methodology gap. The previous alignment correction took `dx` from one
  reference QR's x only and `dy` from the other's y only, discarding
  the other two known coordinates and representing only pure
  translation, with no way to capture rotation or scale. Now, when both
  reference QRs are found, solves a full similarity transform
  (translation + rotation + uniform scale) using all four known
  coordinates together. Verified against known synthetic cases first,
  then against the real batch: **4/4 students now fully correct, up
  from 3/4** — the previously-missed mark now measures unambiguously
  marked (`0.655` vs `0.19` threshold), with a real, measurable
  rotation (`-0.792°`) the old method couldn't represent at all. Falls
  back to the existing single-axis translation when only one reference
  is found.

- **Fixed a ~11px "tilt" between the two section-bubble overlay
  circles**, present on every page's override thumbnail. The two
  bubble positions were calibrated independently (2 samples each) and
  ended up with slightly different Y values; measuring actual page
  rotation directly showed it could only account for ~2px of
  divergence, far less than the ~11px gap — so the two slots' Y is now
  averaged to a shared value. Confirmed no detection regression across
  all 4 real students.

- **Made the alignment-correction log explicit about which reference
  QR(s) were actually found**, instead of just showing a `dx`/`dy` that
  looked identical whether a small genuine correction was computed or a
  missing reference silently defaulted to zero. Also fixed: the log
  previously skipped entirely when both deltas were zero, so "both
  references missing" produced no output at all.

- **Refined the QR fallback region order to `UC, LL, LR, UR, full`,
  dropping `UL` entirely.** `UL` was never a separate QR instance — just
  the same physical top QR as `UC`, re-cropped at strictly worse
  resolution, so it could never succeed where `UC` hadn't. `LL`/`LR`
  (the genuinely redundant footer QR codes) now get the same tight-box,
  dedicated-high-resolution treatment `UC` already had, including the
  alignment-reference lookup used for bubble X-correction. Confirmed
  against all 4 real students and the two originally-reported failing
  pages: `LR` successfully decodes both, `LL` succeeds on one — concrete
  evidence the improved fallback chain would likely recover both pages'
  IDs independent of whatever `UC` itself is doing.

- **Added an opt-in debug mode** that captures and displays the actual
  image handed to `jsQR` for every region attempted on any page that
  fails QR detection. `jsQR`'s own API can't distinguish "found a QR but
  couldn't decode it" from "found nothing" — both just return `null` —
  so this is the most direct way to judge what actually happened: is
  the QR even in this crop, and does it look damaged, blurry, or
  skewed? Off by default, with zero effect on existing behavior when
  unchecked.

- **Fixed a silent logging gap where a failed QR region attempt produced
  no log output at all.** On a total failure, the log previously only
  ever showed "QR not detected" with zero evidence of what was actually
  tried — now lists all 6 regions' individual outcomes in one line.
  Successful pages are unaffected; the log stays exactly as concise as
  before.

- **Added each packet's starting page number to the section review
  gallery**, for cross-referencing against the original PDF.

- **Added a dashed box on the QR override thumbnail showing the actual
  search extent (`UC_BOX`), not just the tight expected-position
  marker.** The tight box alone visually implied a much smaller search
  than what's really performed — the real search region is 3x larger
  in each dimension and tries several further fallback regions beyond
  that before giving up.

- **Unified the two separate section-bubble review areas into one
  gallery.** Every packet now gets a thumbnail, a background color
  (green = resolved, red = ambiguous), and an always-present override
  dropdown in the same row — any packet, resolved or not, can be
  corrected in one pass, rather than needing a separate "needs
  override" panel for ambiguous ones only.

- **Recalibrated `QR_EXPECTED_BOX`, `BR_QR_EXPECTED_BOX`, and
  `BUBBLE_POSITIONS` using the real production batch's own measurements.**
  3/4 students fully correct (up from 2/4): fixes a previously
  catastrophic miss for a student whose top QR couldn't be located at
  all, since the improved baseline alone now gets close enough even
  without a per-document correction.

- **Root-caused a real false positive completely, using the actual
  production scan log.** A missing bottom-right reference QR (confirmed:
  `jsQR` failed to locate it on this specific page, though a different
  detector succeeded) left the sample circle straddling a bubble's own
  printed ring edge, reading confidently "marked" despite a genuinely
  blank interior. Reproducing the exact logged correction values against
  the real page matched the reported fill values almost exactly.

- **Confirmed the LL/LR redundant QR codes work as designed** for a page
  whose top QR has a genuine print defect — both independently decode
  correctly, meaning that page's assessment-ID assignment was never
  actually at risk, only its usability as an alignment reference.

- **Added an always-on "review all sections" gallery**, shown whenever
  `sections` is configured, regardless of outcome — a confident
  single-match result can still be wrong, and the override panel alone
  only ever shows packets that failed to resolve, so this closes a real
  blind spot. Every packet now gets a thumbnail (green circle on the
  picked bubble, red on the rest), not just ambiguous ones.

- **Widened the QR search region's vertical margin by 40%, based on real
  production scan data.** Debugging a real print-fill-scan batch (Fujitsu
  PaperStream scanner, 4 students) found more page-to-page vertical
  drift than horizontal — ADF paper-feed variance. `QR_EXPECTED_BOX`'s
  height increased 40% (width unchanged, vertical center preserved),
  which flows through to `UC_BOX` (the actual QR search region, not
  just the thumbnail overlay) via the existing 3x derivation. Verified
  no regression across all 4 real students in the batch.

- **Fixed a real QR decode failure on a user-reported scan, caused by
  aliasing rather than a cropping bug or an unreadable code.** Testing a
  range of render resolutions showed pass/fail flipping non-monotonically
  (174dpi passed, 176 failed, 178 passed again) — the old `UC_SCALE`
  (2.4) happened to land in a dead zone for that QR's specific module
  size. Fixed by narrowing the `UC` search region to 3x the linear
  dimensions of the calibrated `QR_EXPECTED_BOX` and raising `UC_SCALE`
  to 4.0 for real margin past the dead zone. The narrower region actually
  makes this cheaper overall despite the higher resolution. Verified
  against the failing page (now passes) and 10 previously-working pages
  across two other real scans (no regression).

- **Fixed override-panel thumbnails being too small to actually read.**
  Both the QR-override and section-override thumbnails were shrunk
  full-page images; now each crops to just the relevant corner instead
  — top-left for the assessment ID/QR, top-right for the Section
  bubbles — rendered larger and legibly through a shared display width.

- **Added overlays on both thumbnails marking exactly where the QR and
  section bubbles are expected.** The section overlay reuses the same
  `BUBBLE_POSITIONS`/`BUBBLE_RADIUS_FRACTION` the detection code itself
  uses, so it's precise by construction. The QR overlay needed a new,
  separately-calibrated `QR_EXPECTED_BOX` — the existing UC detection
  region is deliberately large for search robustness and mostly fell
  outside the tight thumbnail crop, landing awkwardly through unrelated
  text rather than bracketing the QR.

- **Fine-tuned `THUMB_RIGHT_CROP`'s vertical position** (`y0: 0.035, y1: 0.115`,
  up from `0.025`/`0.105`) for a better-centered thumbnail crop.

## [0.14.0] - 2026-09-23

### Added

- `docs/_extras/splitter/index.html`: A web app and supporting documentation.
    The python is likely to be superseded by this app.
