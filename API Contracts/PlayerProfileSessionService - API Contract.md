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
