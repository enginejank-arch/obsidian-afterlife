# AFTERLIFE — PlayerProfileSessionService API Contract

Status: Implemented and wired into both place bootstraps.

## Modes

- Lobby: load profile on PlayerAdded.
- Match: load profile only after MatchArrivalService fires verified PlayerAdmitted.

## API

- Start()
- IsLoaded(player)
- Destroy()

## Rules

- A player may not use WaitingRoomServer actions until IsLoaded is true.
- MatchPlace profile loading cannot begin before the transfer record and reserved-server identity are validated.
- DataStore lock conflicts and transient persistence errors are retried.
- The player is not admitted to gameplay until profile load completes.
- PlayerRemoving releases the session lease.
- Destroy disconnects listeners and releases currently loaded profiles.

## Events

ProfileLoaded BindableEvent fires with the Player and safe profile snapshot after successful load.

## Current implementation

src/server/Services/PlayerProfileSessionService.lua

## Remaining work

- Tune load retries and lease duration with production telemetry.
- Add a safe recovery UX for profile lock conflicts.
- Wire MatchRuntimeService to wait for all roster profiles before match initialization.


## Reconnect and teardown ownership addendum — static review 2026-12-26

The current `_loading[userId]` boolean is not sufficient ownership for asynchronous workers: PlayerRemoving can clear it, a replacement Player can start another worker, and the older worker can later clear the newer worker's flag. A future correction must use a monotonically increasing generation or unique token per UserId, bind it to the Player instance, and allow a worker to clear/publish only while it still owns the current token. Invalidate the token on PlayerRemoving and Destroy. See `04 - Research/19 - Admission Profile and Objective Graph Static Review.md` (SESSION-002). No source changes were made.


## Worker ownership addendum — static review 2026-12-26

Existing SESSION-002 remains: `_loading[userId]` is a boolean, and a stale worker can clear a newer Player instance's loading marker after reconnect. Require a unique per-load worker token/generation bound to the exact Player instance; only the matching worker may clear the marker or publish profile-loaded state. Invalidate the token on PlayerRemoving and Destroy, and recheck after every yielding load attempt. See research 19 and related lifecycle matrix in `04 - Research/24 - Match Initialization and Shutdown Fencing Static Review.md`.

No source implementation or tests were performed.
