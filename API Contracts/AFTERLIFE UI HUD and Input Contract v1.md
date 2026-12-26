# AFTERLIFE UI, HUD, and Input Contract v1

Version: 1.0 | Status: Proposed design; no client implementation authorized

## Ownership

Client owns layout, input capture, focus, local animation, camera, and presentation. Server owns game state and authorization. UI may show pending intent but never unconfirmed objective, inventory, reward, purchase, role, or outcome as committed.

## Semantic actions and contexts

Candidate semantic actions: Move, Look, Jump, Sprint, Crouch, Interact, PrimaryAbility, SecondaryAbility, Ping, OpenMenu, Confirm, Cancel, Navigate. Availability depends on role, phase, device, and owner policy.

Candidate contexts: LobbyNavigation, SurvivorGameplay, ThreatGameplay, ModalMenu, ResultsNavigation, optional Spectator/Rejoin. A modal suppresses conflicting gameplay input. The Input Action System is a candidate, but captured docs include a BetaAlert; re-check release status. Keep semantic actions independent of binding API.

## Screen states

Uninitialized, Loading, Ready, Submitting, Pending, Confirmed, RetryableFailure, TerminalFailure, Closing. RequestId correlates commands; EventId deduplicates notifications; SnapshotRevision rejects stale state. Revision gaps trigger a fresh snapshot.

## HUD/accessibility

Each screen declares owner, role visibility, data projection, input actions, focus order, safe-area constraints, accessibility alternative, and retry behavior. Use responsive scale/anchor/layout/constraints, respect touch reserved/thumb zones, and provide keyboard/controller/touch navigation. Critical states use text + icon, never color alone; critical cues cannot be audio-only.

## Privacy and acceptance

Never replicate profile keys, session/claim tokens, receipt IDs, reserved-server secrets, operator recovery records, hidden roles, or private inventory. UI consumes allowlisted snapshots only. Stale responses/duplicate notifications are harmless; supported devices have usable bindings; pending differs from confirmed; hidden information never leaks; controllers clean up on lifecycle changes.
