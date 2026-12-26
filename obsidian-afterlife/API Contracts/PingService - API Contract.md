# AFTERLIFE — PingService API Contract

**Version:** 1.0  
**Status:** Proposed contract — owner approval pending; implementation pending  
**System:** Voice-Independent Team Communication  
**Execution boundary:** Design only. No source implementation, tests, Studio/runtime execution, publishing, deployment or playtesting.

## 1. Purpose

PingService provides short, preset, voice-independent communication signals for admitted participants. Pings communicate intent or coarse map context; they do not reveal hidden player positions, create objective progress, authorize actions or replace moderation/chat policy.

The V1 default is a fixed ping wheel with icon/shape/label and optional captioned audio. Editable text is not included by default.

## 2. Ownership

- PingService owns ping validation, recipient policy, cooldown/rate limits, expiry and transient delivery.
- MatchService/participant-state owner supplies current MatchId, role and participant state.
- MapLoader/manifest supplies approved stable regions and visible target IDs.
- Client UI presents semantic pings; it does not decide recipients or hidden-state visibility.
- ObjectiveService, ResourceService, ShelterService and ThreatService remain the owners of gameplay state; a ping never mutates them.
- TextChatService remains the platform chat path if text chat is enabled; PingService is not a custom chat replacement.

## 3. Preset ping catalog

Candidate fixed phrases/categories:
- Danger;
- Regroup;
- Objective;
- Resource;
- Need Help;
- Shelter;
- Extraction;
- Quiet;
- Follow.

Each ping has PingType, localization key, icon/shape token, optional semantic audio cue/caption, allowed roles, allowed phases, recipient policy and cooldown profile.

The final catalog and role permissions require owner approval. No freeform text, arbitrary URLs, custom images or client-supplied chat strings are accepted by PingService.

## 4. Constructor

PingService.new(dependencies)

Required:
- Players;
- current match/participant state provider;
- versioned MapContext/region registry;
- RemoteEvent transport;
- Clock;
- approved PingCatalog;
- cooldown/rate-limit policy;
- Logger.

## 5. Request envelope

Client sends:
- ProtocolVersion;
- RequestId;
- MatchId/MapVersion as stale-context hints;
- PingType from the fixed catalog;
- optional TargetStableId for a currently visible/approved target;
- optional coarse DirectionHint/RegionHint where the catalog permits it.

Client never sends authoritative UserId, recipient list, role, world position, hidden target location, map Instance path, message text or effect.

Server derives the invoking Player, role, participant state, target visibility, region, recipient set, expiry and PingId.

## 6. Public API proposal

- PingService.new(dependencies)
- Start() -> Started | AlreadyStarted | ServiceUnavailable
- SubmitPing(player, requestEnvelope) -> Accepted | AlreadyApplied | Rejected | Conflict | Pending | Unavailable, pingSnapshotOrNil, reason
- GetPingStatus(player, requestId) -> Found | NotFound | Pending | Unavailable, pingSnapshotOrNil, reason
- ClearExpired(matchId) -> Cleared | Pending | Unavailable, summaryOrNil, reason
- DestroyMatch(matchId, reason) -> status, cleanupSummaryOrNil, reason
- Destroy()

PingId is server-generated and stable for the accepted ping. RequestId is client correlation only.

## 7. Validation and privacy

- Exact connected/admitted Player and current MatchId/MapVersion.
- Role/participant state and current phase allowlist.
- PingType exists in the pinned catalog.
- TargetStableId resolves to a server-owned target and is visible/allowed for the sender.
- Region/direction hints are bounded and quantized.
- Per-player and per-match rate limits apply.
- Recipients are derived from approved team/role policy.
- No ping reveals exact hidden survivor/threat positions or server-only objective conditions.
- A target that streams out does not invalidate the ping record; client renders by stable ID/coarse region snapshot.
- Ping expiry and cleanup are server-owned.

## 8. Response and notification

Response:
- ProtocolVersion;
- RequestId;
- PingId;
- Status;
- ReasonCode;
- expiry timestamp;
- safe ping snapshot.

Notification:
- EventId;
- MatchId/MapVersion;
- PingId;
- sender display identity as allowed by privacy rules;
- PingType;
- coarse target/region/direction;
- expiry;
- localization/icon/audio cue IDs.

No raw player coordinates or hidden target positions are replicated.

## 9. Accessibility and device parity

- One semantic ping maps to keyboard/mouse, gamepad and touch.
- Pings use shape/icon/label; color is never the only cue.
- Critical pings have visual equivalents and optional captioned audio.
- No voice chat is required for objectives or counterplay.
- Reduced-effects and audio-muted users retain full meaning.

## 10. Future ideas

- Context-aware ping wheel ordering based on currently valid target types.
- Team ping history strip with bounded retention.
- Accessibility preset for audio/caption emphasis.
- Ping abuse and spam telemetry using aggregate counts, not private position logs.
- Creator-safe spectator ping filtering.

## 11. Owner decisions

- Final PingType catalog and role visibility.
- Whether threat player can ping environmental threats or only ability intent.
- Recipient policy for eliminated/spectating participants.
- Ping expiry, cooldown and rate-limit values.
- Whether any typed text is ever allowed and which TextChatService filtering policy applies.

## 12. Status

- [x] Fixed-preset, voice-independent communication boundary defined.
- [x] Request/response identity and privacy rules defined.
- [x] Role/phase/target validation and recipient derivation specified.
- [x] Accessibility/device parity specified.
- [ ] Owner approval of catalog/permissions/rate limits.
- [ ] Source implementation separately authorized.
- [ ] Verification separately authorized.

No implementation or tests were performed.
