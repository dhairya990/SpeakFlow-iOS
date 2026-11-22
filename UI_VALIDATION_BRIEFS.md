# SpeakFlow UI validation briefs — Stage 1

## Status and rule of use

**Status: proposed; requires product/design approval before UI implementation.**

The current SwiftUI views are useful as a design direction, but not an approved
or validated final UI. The legacy UIKit app is a behavior reference only. No
legacy fixed geometry, and no current prototype layout, should be copied solely
because it exists.

For every implementation pass, retain the listed behavior, apply the responsive
requirements in `CLAUDE.md`, and verify all listed states and traits. Product
data shown in the current prototype is fixture data; it must not be presented as
real user data.

## Shared acceptance criteria

Every screen below must be checked with:

- compact iPhone portrait, large iPhone portrait, iPad regular width, and iPad
  split view;
- landscape when the feature remains usable in landscape;
- default and accessibility Dynamic Type, VoiceOver, Reduce Motion, light/dark
  mode, safe areas, and keyboard presentation when inputs exist;
- loading, populated, empty, and error states when the feature reads data;
- no clipping, overlap, horizontal overflow, hidden buttons, or controls below
  the custom tab bar/sheet/keyboard.

Decorative artwork may have bounded fixed dimensions. Content containers,
navigation, text, grids, and primary actions must adapt to available space.

## 1. Launch, onboarding, authentication, and premium

**Current proposed reference:** `ContentView`, `Onboarding`, and `Premium`.

**Retain:** a calm, encouraging entry flow; paged onboarding; a premium offer;
clear route transitions.

**Do not copy:** in-memory completion/subscription flags, fixed 384/400-point
background art, one-line title constraints, or a paywall dismissal that implies
a purchase.

**Required UI states:** launch/loading; signed out; onboarding pages; signup,
login, recovery, validation, and auth failure; entitlement loading; purchase,
restore, cancellation, pending, and error.

**Responsive intent:** use a vertically scrollable content region with a
safe-area-aware bottom action area; scale/crop decorative art independently of
text; on iPad constrain readable content width rather than stretching cards.

**Approval required:** whether current onboarding/premium visuals are the
approved direction, the required profile fields, and final paywall copy.

## 2. Home dashboard and therapy plan

**Current proposed reference:** `HomeDashboardView`, `PracticeDashboardView`,
and `TherapyPlanSheetView`.

**Retain:** Home/Exercise/Insights/Library navigation; quick access to guided
breathing, a daily plan, practice, game, and profile.

**Do not copy:** the hard-coded user/score/streak values, remote placeholder
avatar, iPhone-only two-column bento assumptions, or the fixed-size progress
rings/sheet position.

**Required UI states:** first-time empty dashboard; loading; active plan;
completed daily goal; network error; expired subscription; long display name;
zero and long activity history.

**Responsive intent:** adapt action cards from a single-column compact layout
to a multi-column regular-width grid; cap card/content width on iPad; preserve
the bottom navigation and central action above safe areas; present the plan in
a sheet whose detent and content scroll correctly at accessibility text sizes.

**Approval required:** dashboard information priority and which actions belong
in the first release.

## 3. Exercise catalog and lesson player

**Current proposed reference:** `PracticeExercisesView`; legacy behavior also
includes day selection and Introduction/Module/Practice/Conclusion media steps.

**Retain:** discoverable practice content, a clear current exercise, duration,
and completion progress.

**Do not copy:** legacy day-cell geometry, hard-coded media mapping, or static
exercise completion visuals.

**Required UI states:** loading catalog; no assigned exercises; current/locked/
complete exercise; long localized titles; missing media; media loading/error;
playing/paused/ended; completion and retry.

**Responsive intent:** use an adaptive grid/list decision based on width; make
cards grow vertically for long text; use a dedicated, scrollable player detail
screen with a persistent reachable play action.

**Approval required:** whether legacy 30-day sequencing and four lesson phases
are retained, and whether lesson media is bundled or remote.

## 4. Guided breathing

**Current proposed reference:** `GuidedBreathingView` and
`BreathingSessionView`.

**Retain:** duration choice, calming visual cue, session control, and optional
audio.

**Do not copy:** fixed decorative offsets, a fixed-size breathing orb, or a
custom overlay that can trap/hide controls.

**Required UI states:** duration choice; active/running; paused; completed;
audio unavailable; audio disabled; interruption; and early exit confirmation.

**Responsive intent:** size the animation from available container space with
minimum/maximum bounds; preserve session controls and status text in compact
height and landscape; provide semantic VoiceOver labels rather than relying on
animation alone.

**Approval required:** breathing durations, audio behavior, and completion
feedback.

## 5. AI-guided speech session and model feedback

**Current proposed reference:** `AISessionFlowView` and its Listen, Speak,
Analyze, and Feedback subviews.

**Retain:** a clear step sequence and encouraging practice feedback.

**Do not copy:** simulated timers/progress, hard-coded prompt/feedback text,
fixed multi-step rows that truncate, or clinical-sounding conclusions.

**Required UI states:** permissions request/denied; prompt loading; playback;
recording; stop/retry; analysis in progress; no/invalid audio; model unavailable
or inference failure; feedback; and next/practice-again.

**Responsive intent:** the stepper must reflow or become a compact progress
indicator on narrow widths; text and feedback cards must grow vertically;
record controls remain reachable with keyboard/safe areas and in landscape.

**Approval required:** final prompt/feedback language and whether the `.ptx`
model replaces or complements the legacy model.

## 6. Speech game

**Current proposed reference:** `SpaceSpeechGameView`.

**Retain:** spoken-word game loop, score/lives, clear start/end states.

**Do not copy:** absolute game coordinates outside the game canvas, assumptions
about a portrait iPhone playfield, or microphone capture after exit.

**Required UI states:** pre-game permission/rules; active game; pause;
interruption; recognition unavailable; game over; new high score; retry/exit.

**Responsive intent:** keep coordinate-based elements inside a measured game
canvas; calculate all spawn/player bounds from it; place HUD/actions outside or
safe within the canvas; use an alternate compact-height/landscape layout.

**Approval required:** target word content, score/lives rules, and whether iPad
is a first-release game target.

## 7. Insights and technique library

**Current proposed reference:** `ProgressInsightsView` and
`TechniqueLibraryView`.

**Retain:** understandable progress summaries, activity breakdown, achievements,
and searchable/filterable techniques.

**Do not copy:** static charts, fixed-width achievement cards, or a chart that
communicates a medical diagnosis.

**Required UI states:** loading; no practice history; partial history; error;
period change; long values; search empty; filter empty; technique detail;
offline cached content.

**Responsive intent:** charts use the container width with an accessible text
summary/table alternative; library controls wrap or move into an accessible
menu; cards change column count with available width.

**Approval required:** score definitions, time ranges, achievement rules, and
whether technique content is local or remotely managed.

## 8. Profile, settings, and experts (conditional)

**Current proposed reference:** `ProfileSettingsView`; expert/map UI is legacy
only and is conditional on release scope.

**Retain:** profile edit, speech/settings preferences, reminders/privacy, and
sign out. Retain expert search/detail/map only if explicitly approved.

**Do not copy:** fixed profile identity/settings values, placeholder contact
data, or the legacy map auto-location behavior.

**Required UI states:** profile loading/edit/save/failure; image upload;
session/sign-out confirmation; settings persistence; and, if retained, expert
loading/search/empty/detail/location-permission/map-unavailable.

**Responsive intent:** settings rows support wrapping labels and large toggles;
editable fields accommodate keyboard; iPad uses a readable centered form; map
detail respects sheet detents and location permission state.

**Approval required:** profile fields, reminder design, and whether the expert
directory is in scope.

## Implementation order after approval

1. Shared responsive design primitives and root routing.
2. Launch/onboarding/auth/premium.
3. Home dashboard, tab navigation, profile, and settings.
4. Exercise catalog/player, guided breathing, and library.
5. AI session/model result UI, game, and insights.
6. Conditional expert directory/map.

No step above includes Supabase, StoreKit, recording, or model integration
logic; those are subsequent stages in `MIGRATION_PLAN.md`.
