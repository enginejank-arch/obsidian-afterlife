--!strict
-- RUINED_SEASON | ThreatAbilityCatalog
-- Proposed V1 ability identities and counterplay contracts. Numeric tuning,
-- animation/audio/VFX asset IDs and executable effect handlers remain TBD.
-- ThreatService must route effects to their owning domain services.

local ThreatAbilityCatalog = {}

local function ability(id: string, role: string, mode: string, effect: string, warning: string, counterplay: string, limit: string)
	return table.freeze({
		AbilityId = id, ThreatRole = role, ControllerMode = mode,
		Effect = effect, Warning = warning, Counterplay = counterplay,
		HardLimit = limit, Status = "Proposed",
	})
end

local DEFINITIONS = table.freeze({
	HF_SCENT_TRACE = ability("HF_SCENT_TRACE","Warden","EmbodiedHunter","Briefly infer a broad recent-trail sector.","Directional scent tell and temporary sector cue.","Break route predictability, pause, use a decoy or change elevation.","Never exact persistent tracking or wallhack."),
	HF_POUNCE = ability("HF_POUNCE","Warden","EmbodiedHunter","Committed gap-close attack.","Distinct body wind-up, launch tell and attack lane.","Sidestep, use cover or bait the commitment.","A miss creates a readable recovery window."),
	HF_ROOT_SNARE = ability("HF_ROOT_SNARE","Warden","EmbodiedHunter","Place a limited route trap.","Ground/root disturbance and visible tell.","Spot, disarm or route around.","Cannot occupy protected spawn, objective or extraction volumes."),
	HF_ECHO_HOWL = ability("HF_ECHO_HOWL","Warden","EmbodiedHunter","Infer a rough recent activity sector.","Directional wind-up and audio/visual cue.","Stop noisy action, use a decoy or reposition.","No exact position reveal and no voice-chat dependency."),
	HF_SHADOW_STEP = ability("HF_SHADOW_STEP","Warden","EmbodiedHunter","Brief reposition or concealment.","Entry/exit cue with directional clue.","Watch the exit, reposition and punish recovery.","Cannot deal damage while concealed; transition is telegraphed."),
	FV_PRESSURE_FRONT = ability("FV_PRESSURE_FRONT","Tempest","EnvironmentController","Create a bounded storm-pressure region.","Forecast band, wind direction and environmental cues.","Relocate, use cover, choose an alternate route or secure exposed supplies.","No unavoidable global damage or removal of every route."),
	FV_FLASH_FLOOD = ability("FV_FLASH_FLOOD","Tempest","EnvironmentController","Create a temporary low-route flood hazard.","Visible waterline, flow direction and rising-water cue.","Reach high ground, use an approved barrier or reroute.","Never flood every critical route or all shelter zones."),
	FV_GRID_BLACKOUT = ability("FV_GRID_BLACKOUT","Tempest","EnvironmentController","Temporarily interrupt electrical infrastructure.","Transformer hum/flicker and clear power-state UI.","Use backup power, emergency lighting or an alternate circuit.","Cannot hide essential objective or hazard information."),
	FV_STRUCTURAL_SHOCK = ability("FV_STRUCTURAL_SHOCK","Tempest","EnvironmentController","Create localized debris/collapse pressure.","Creak, dust, marked danger zone and countdown.","Evacuate, reinforce or route around.","Cannot destroy every shelter or objective interaction."),
	RF_TOLLING_BELL = ability("RF_TOLLING_BELL","Bellman","EmbodiedHunter","Activate a placed bell network to create a temporary pressure sector.","Bell strike and visible direction/sector pulse.","Leave the marked sector, use cover or silence optional noise sources.","Does not reveal exact position; sector expires."),
	RF_MIRROR_LURE = ability("RF_MIRROR_LURE","Bellman","EmbodiedHunter","Create one bounded false cue at a registered lure point.","Consistent visual/audio signature distinguishing lure from real Survivor.","Verify through a second sensory channel or route around.","No false objective-completion prompt, system message or fake Survivor UI."),
	RF_RIDE_REVERSAL = ability("RF_RIDE_REVERSAL","Bellman","EmbodiedHunter","Temporarily change one attraction/route segment.","Mechanical clank, light sequence and affected-route marker.","Use alternate Midway or maintenance route.","One route segment only; cannot close all mandatory paths."),
	RF_SHOWTIME = ability("RF_SHOWTIME","Bellman","EmbodiedHunter","Committed short-range attack rush from a readable lane.","Spotlight/stance wind-up and marked approach lane.","Sidestep, break line of sight or use cover.","Attack ends in recovery; no instant multi-hit lock."),
	AF_GROUNDING_BLOW = ability("AF_GROUNDING_BLOW","Breaker","EmbodiedHunter","Heavy ground impact in a bounded nearby area.","Foot plant, raised arms and marked impact cue.","Leave the marked radius or use hard cover.","Strong recovery after miss; no repeated stun chain."),
	AF_RIPPER_CHARGE = ability("AF_RIPPER_CHARGE","Breaker","EmbodiedHunter","Committed line-of-sight rush.","Shoulder set, audible rev and visible lane.","Step off the lane, break sight or use machinery cover.","Cannot steer instantly through sharp turns; recovery after collision/miss."),
	AF_FORGE_LOCK = ability("AF_FORGE_LOCK","Breaker","EmbodiedHunter","Temporarily jam one registered door/route segment.","Warning light and mechanical locking sequence.","Use alternate route or emergency release after expiry.","Cannot close all mandatory paths or extraction."),
	AF_TEMPERED_HIDE = ability("AF_TEMPERED_HIDE","Breaker","EmbodiedHunter","Brief defensive tempering trading speed for resilience.","Glow/heat shimmer and clear state cue.","Disengage, route around or wait out the state.","No hidden invulnerability; reduced mobility and explicit expiry."),
	CR_WIND_SHIFT = ability("CR_WIND_SHIFT","Wildfire","EnvironmentController","Change direction of a bounded active fire/smoke region.","Windsock/flag, forecast arrow and audio/visual cue.","Reroute, use a firebreak or move to cleared/low-fuel ground.","Cannot shift fire onto every safe route."),
	CR_SPOT_FIRE = ability("CR_SPOT_FIRE","Wildfire","EnvironmentController","Start a localized ignition in an eligible fuel region.","Ember fall, marked ignition patch and countdown.","Use water/suppression, leave the marked zone or use a firebreak.","Cannot ignite spawn, required interaction or extraction volumes."),
	CR_SMOKE_SURGE = ability("CR_SMOKE_SURGE","Wildfire","EnvironmentController","Create bounded smoke/visibility pressure.","Smoke-front edge and direction cue.","Move to clear air, follow persistent landmarks and route cues.","Preserve objective UI, hazard-edge cues and navigation contrast."),
	CR_FALLING_TIMBER = ability("CR_FALLING_TIMBER","Wildfire","EnvironmentController","Cause a marked tree/limb fall in an eligible zone.","Cracking/creaking and projected fall direction.","Exit the marked fall zone.","Never destroys a unique mandatory route or blocks both routes."),
})

function ThreatAbilityCatalog.Get(abilityId: string)
	return DEFINITIONS[abilityId]
end

function ThreatAbilityCatalog.GetForThreat(threatRole: string): {any}
	local result = {}
	for _, definition in pairs(DEFINITIONS) do
		if definition.ThreatRole == threatRole then table.insert(result, definition) end
	end
	table.sort(result, function(a, b) return a.AbilityId < b.AbilityId end)
	return result
end

function ThreatAbilityCatalog.GetAllIds(): {string}
	local result = {}
	for abilityId in pairs(DEFINITIONS) do table.insert(result, abilityId) end
	table.sort(result)
	return result
end

return table.freeze(ThreatAbilityCatalog)
