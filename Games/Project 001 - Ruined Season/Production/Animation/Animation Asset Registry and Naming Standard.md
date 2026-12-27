# Ruined Season Animation Asset Registry, Naming Standard, and Handoff Contract

**Status:** Design proposal for the vault  
**Scope:** Documentation only. This file does not create Roblox assets, upload animations, assign asset IDs, or authorize implementation.

## 1. Purpose

Give every future animation a stable, searchable identity from brief through review and eventual integration. The registry is intended to prevent duplicate clips, ambiguous names, accidental gameplay authority, and handoff gaps between animation design, character rigging, UI/audio presentation, and engineering.

This standard is a proposal. Existing approved gameplay contracts and project architecture take precedence. Unknown rig names, ability identifiers, asset IDs, owners, and timing values remain explicit placeholders until confirmed in the vault.

## 2. Non-negotiable boundaries

- Animation is presentation, never gameplay authority.
- Server-authoritative state and action timing govern threat windows, hit results, damage, stun, objectives, rescue, extraction, and rewards.
- A clip must not alter reach, hitboxes, collision, movement speed, action windows, invulnerability, or other gameplay outcomes.
- Gameplay locomotion and combat use no root motion unless a separate movement contract explicitly approves it.
- Client presentation may react to validated, revisioned state and approved local locomotion. It must not infer a successful gameplay outcome from a pose or marker.
- Animation markers may synchronize presentation-only sounds, particles, and hand-contact effects. They must not trigger gameplay effects.
- Unapproved mechanics stay out of the registry. Rescue, carry, drag, revive, and healing clips are conditional on an approved mechanic contract.
- Mobile readability, reduced-motion settings, audio-off parity, grayscale/color-vision readability, and performance are review requirements.
- Do not invent asset IDs, claim uploads, or describe a clip as runtime-validated without evidence.

## 3. Naming convention

Use a stable semantic key, not a filename that describes only the pose.

**Proposed key pattern**

`RS_<ROLE>_<SUBJECT>_<ACTION>_<VARIANT>_<REV>`

Examples below are illustrative naming patterns, not approved ability names:

- `RS_WARDEN_THREAT_TELEGRAPH_PRIMARY_R01`
- `RS_SURVIVOR_MOVE_SPRINT_START_R01`
- `RS_SHARED_OBJECTIVE_INTERACT_LOOP_R01`

### Token rules

| Token | Meaning | Rule |
|---|---|---|
| `AL` | Project prefix | Fixed |
| `ROLE` | WARDEN, SURVIVOR, SHARED, ENV | Controlled vocabulary |
| `SUBJECT` | Threat, move, objective, escape, ambience, etc. | Short semantic noun |
| `ACTION` | Telegraph, recover, sprint, interact, idle, etc. | Verb or state |
| `VARIANT` | Primary, alternate, injured, left, right, etc. | Use only when behavior differs |
| `REV` | Revision | `R01`, `R02`; never overwrite review history |

Use uppercase ASCII and underscores. Avoid character names, dates, asset IDs, rig-version guesses, and subjective labels such as “cool” or “final” in the semantic key. A revision is not an approval status.

## 4. Registry record template

Create one record per distinct authored clip. Variants that have different timing, silhouette, transitions, or gameplay-facing readability require separate records.

```yaml
animation_key: RS_<ROLE>_<SUBJECT>_<ACTION>_<VARIANT>_R01
display_name: "<human-readable name>"
status: proposed # proposed | approved_for_authoring | in_review | approved_for_integration | retired
purpose: "<what the player should understand or feel>"
role: "<WARDEN | SURVIVOR | SHARED | ENV>"
subject: "<semantic subject>"
action_state: "<state or action from an approved contract, or TBD>"
source_contract: "<vault path and section, or TBD>"
rig_target: "TBD"
clip_family: "<locomotion | threat | interaction | escape | ambient | UI-adjacent>"
start_condition: "<validated state or approved local movement condition>"
end_condition: "<validated state or approved local movement condition>"
interruptions:
  - "<higher-priority state or event>"
blend_in: "TBD"
blend_out: "TBD"
looping: false
root_motion: disabled
markers:
  - name: "<presentation-only marker>"
    purpose: "<sound, particle, or visual synchronization>"
    gameplay_authority: none
readability:
  near: "<required silhouette/read>"
  mid: "<required silhouette/read>"
  far: "<required silhouette/read>"
accessibility:
  reduced_motion: "<fallback>"
  audio_off: "<visual information retained>"
  grayscale: "<silhouette/value contrast check>"
performance:
  mobile: "<cost and fallback>"
  concurrency: "<expected simultaneous instances>"
review_evidence: []
known_risks: []
open_questions: []
asset_id: null
upload_status: not_created
integration_status: not_integrated
```

Do not fill unknown fields with plausible guesses. Use `TBD` or `null` until the source contract or responsible owner supplies the value.

## 5. Controlled status lifecycle

1. **proposed**: A concept exists; no production commitment.
2. **approved_for_authoring**: The relevant design and gameplay contracts have been checked; animation authoring may begin.
3. **in_review**: A candidate clip exists and is being checked against the brief.
4. **approved_for_integration**: Review evidence is recorded and the clip is eligible for an engineering handoff. This does not claim that integration has occurred.
5. **retired**: Superseded or no longer required. Preserve its key and history; never silently recycle it.

Approval must identify the reviewer and evidence in the record. A status change alone is not proof of testing.

## 6. Clip-family requirements

### Warden threat and attack presentation
- Separate anticipation, active, resolution, and recovery readability.
- The anticipation must communicate the committed threat direction or area without exposing hidden information.
- The active pose must remain legible at practical camera distances and must not visually imply a hit before server confirmation.
- Recovery must not suggest a gameplay lockout longer or shorter than the authoritative contract.
- Do not use a marker to open, close, or resolve a hit window.

### Survivor locomotion and condition states
- Preserve recognizable direction and movement intent across idle, start, loop, stop, turn, and interruption.
- Injured or exhausted presentation must not silently change actual speed or control authority.
- Avoid abrupt pose pops when a state is interrupted by a validated higher-priority state.
- If a condition is not part of an approved gameplay contract, do not add a dedicated condition animation.

### Objective interactions
- Communicate approach, contact, sustained interaction, interruption, and confirmed completion as distinct presentation beats where appropriate.
- The client must not declare objective progress or completion from animation time or marker events.
- Hand placement and prop contact should be visually convincing without requiring gameplay-affecting root motion.

### Escape, rescue, and other conditional sequences
- Author only after the underlying mechanic and its participants/states are approved.
- Keep success presentation separate from the authoritative success event.
- Provide interruption and failure exits if the mechanic contract requires them.
- Do not imply that a teammate can be carried, revived, dragged, or healed unless that mechanic is explicitly approved.

### Ambient and lobby presentation
- Keep ambient motion non-blocking and non-interactive unless a separate contract says otherwise.
- Avoid high-frequency motion that competes with threat cues or causes unnecessary mobile cost.
- Provide reduced-motion alternatives and ensure ambient animation carries no required gameplay information.

## 7. Readability review matrix

Every candidate should be reviewed in representative gameplay framing, not only in the animation editor.

| Review distance/context | Questions |
|---|---|
| Close | Are contacts, limb paths, and transitions clean? Are there clipping or penetration artifacts? |
| Mid | Is the action/state immediately recognizable? Can the player distinguish anticipation from active motion? |
| Far | Does the silhouette still communicate direction and intent? Are critical cues lost against the environment? |
| Busy scene | Does the clip remain distinguishable amid effects, other characters, and map motion? |
| Mobile framing | Are key poses visible without relying on tiny details? |
| Reduced motion | Is essential information preserved without the full movement? |
| Audio disabled | Can the player still understand the required state from visuals? |
| Grayscale | Does value and silhouette separation survive without hue? |

A clip fails review if its essential cue is available only through sound, color, tiny detail, camera shake, or a long uninterruptible flourish.

## 8. Transition and interruption checklist

For each clip, document and review:

- Valid entry states and the exact contract that defines them.
- Valid exit states and fallback pose/clip.
- Higher-priority interruption cases.
- Whether interruption is immediate, blended, or deferred, with the governing contract identified.
- Loop entry and loop exit behavior, if applicable.
- No one-frame bind pose, limb snap, frozen root, or residual pose after interruption.
- No duplicate playback caused by repeated state snapshots.
- No stale animation continuing after a newer authoritative state revision.
- No success/failure conclusion inferred from clip completion.

The animation system should treat repeated or stale presentation events idempotently where the client architecture requires it.

## 9. Review evidence packet

A candidate review packet should contain:

1. Registry record and source-contract references.
2. Neutral preview of the complete clip.
3. Close, mid, and far gameplay-framing captures.
4. Entry, loop, interruption, and exit examples.
5. Grayscale and reduced-motion review.
6. Audio-off review for any cue that communicates important state.
7. Mobile/performance observations.
8. Known defects, unresolved questions, reviewer, and decision.
9. Revision history linking the prior record and explaining the change.

Do not label editor playback as in-game validation. Record the environment in which each observation was made.

## 10. Handoff gates

| Gate | Required before proceeding |
|---|---|
| Design | Purpose, intended read, and source contract are identified |
| Contract | State ownership, timing authority, and prohibited gameplay effects are clear |
| Authoring | Rig target and technical constraints are confirmed |
| Review | Transition, distance, accessibility, and performance checks have evidence |
| Integration handoff | Stable key, revision, approved status, and evidence packet are present |
| Runtime validation | Performed and documented by an authorized implementation/testing workflow |

This document does not authorize moving through any gate. It defines what information should be present when an authorized owner makes that decision.

## 11. Suggested first registry entries

These are candidate record subjects derived from the existing animation design direction. They are not approvals or final gameplay identifiers:

| Priority | Candidate subject | Why it earns a slot | Dependency |
|---|---|---|---|
| P0 | Warden threat anticipation and recovery | Critical fairness and threat comprehension | Approved Warden action timing |
| P0 | Survivor sprint start, loop, and stop | Core movement readability | Approved locomotion states |
| P0 | Survivor injury locomotion transition | Communicates condition without changing mechanics | Approved injury condition |
| P1 | Objective interaction loop and interruption | Makes sustained interaction understandable | Approved objective state contract |
| P1 | Warden listening/alert stillness | Strong character identity with low motion cost | Approved detection presentation rules |
| P2 | Match-phase ambient transition | Adds atmosphere without competing with gameplay | Approved phase presentation states |

## 12. Open decisions

Leave these unresolved until the relevant project owners or vault specifications provide answers:

- Which exact rig definitions and skeleton versions are authoritative?
- Which state and ability keys are approved for each role?
- What are the project-specific clip length, frame-rate, and blending conventions?
- Which animation review owner approves each clip family?
- What evidence format is required before integration?
- Which reduced-motion fallback behavior is supported by the client architecture?

## 13. Definition of done for this document

- [x] Naming convention and revision rules defined.
- [x] Reusable registry schema supplied.
- [x] Status lifecycle distinguished from implementation status.
- [x] Gameplay-authority boundaries made explicit.
- [x] Clip-family and readability review requirements included.
- [x] Handoff evidence and unresolved decisions documented.
- [ ] Project-specific rig, state keys, timing conventions, owners, and asset IDs supplied by authorized sources.


## Identity migration note — 2026-12-26

This canonical Project 001 production record uses the current game name and a proposed RS_ project prefix for animation keys. The former AL_ examples are historical naming only. The RS_ convention remains a proposal until explicitly approved in the project decision register. No asset IDs have been assigned, uploaded or integrated by this document.


## Legacy vector source filename boundary — 2026-12-26

The 38 existing editable SVG concept-source files retain the historical AF_V_ANIM_ filename prefix. Their filenames are not Roblox asset IDs or approved production animation keys. The RS_<ROLE>_<SUBJECT>_<ACTION>_<VARIANT>_<REV> convention in this document remains a proposal, not an owner-approved rename map. Preserve the existing source paths and nested historical mirror until a complete mapping, compatibility strategy and owner decision cover all 38 SVGs and their 13 pack-note references.
