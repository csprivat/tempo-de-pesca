# ATO II — GDD/ADD Compliance Audit R1

**Audit date:** 2026-08-18  
**Scope:** static runtime-ownership audit of `Itacimirim` against `Tempo_de_Pesca_GDD_v1.0` and `Tempo_de_Pesca_ADD_ATO_II_Itacimirim_v1.0`. No production code, scene, resource, JSON, save, or smoke harness was changed. No runtime smoke was needed to resolve an ownership question.

## 1. Executive Summary

ATO II extends the shared data, `FishAI`, line renderer, inventory, persistence, equipment registry and UI well. Its environment, beach traversal, camera, depth geometry, Bagre narrative, and Maré Mansa cutscene are legitimate act content.

It is nevertheless **not fully compliant** with the governing rule “acts own content; the game owns mechanics.” `ItacimirimCarapicuEncounter` independently owns a fixed, map-wide population lifecycle and bait-selection loop; `ArthurFishingFoundation` independently owns the core cast state and trajectory; and the ATO II catch transition replaces the canonical distance predicate with a shoreline-clearance predicate. These are real gameplay authorities, not presentation-only adapters.

Immediate targeted remediation is necessary before further structural fishing work. The required work is bounded: consolidate the confirmed shared contracts while preserving current ATO I behavior and Itacimirim’s depth/shoreline parameters. ATO II is extending Tempo de Pesca in several systems, but it is also becoming a second implementation of population, cast/encounter selection, and final capture transition.

## 2. Compliance Matrix

| Priority | System | Expected authority | ATO II runtime authority | Classification | Evidence | Remediation needed |
| --- | --- | --- | --- | --- | --- | --- |
| P0 | Fish population/distribution | Shared camera-local reconcile lifecycle; act supplies coverage, weights, depth | `ItacimirimCarapicuEncounter` fixed per-species slots | 🔴 DUPLICATED AUTHORITY | `FishingSpot.gd:1345-1496`; `ItacimirimCarapicuEncounter.gd:125-245` | Yes, P0 |
| P0 | Fish AI/swimming | `FishAI` | `FishAI` plus map containment/depth bounds | 🟢 COMPLIANT | `FishAI.gd:86-99,319-425`; `ItacimirimCarapicuEncounter.gd:210-237,403-445` | No |
| P0 | Fight rules | `FishingFightRules` for stamina/tension/resistance | `FishingFightRules`; map owns shoreline movement | 🟢 COMPLIANT | `FishingFightRules.gd:17-64`; `FishingSpot.gd:747-768`; `ItacimirimCarapicuEncounter.gd:600-660` | No |
| P0 | Landing/catch predicate | Shared `exhausted AND distance <= 150` | `claim_exhausted_catch_after_line_sync` adds clearance and omits distance | 🔴 DUPLICATED AUTHORITY | `FishingSpot.gd:797-798`; `ItacimirimCarapicuEncounter.gd:723-732` | Yes, P0 |
| P0 | Capture commit pipeline | Shared specimen/inventory/save contract | Local orchestration over `GameState` and `SaveManager` | 🟡 EXTRACTION CANDIDATE | `FishingSpot.gd:393-420`; `ItacimirimCarapicuEncounter.gd:812-875` | Yes, P1 |
| P1 | Casting | Shared cast contract; ATO II adapter | Separate `ArthurFishingFoundation` state/trajectory implementation | 🔴 DUPLICATED AUTHORITY | `FishingSpot.gd:545-615`; `ArthurFishingFoundation.gd:212-275,362-410` | Yes, P0 |
| P1 | Fishing line | `FishingLineSimulation` | Direct composition by ATO II adapter | 🟢 COMPLIANT | `FishingLineSimulation.gd:24-102`; `ArthurFishingFoundation.gd:390-404` | No |
| P1 | Hook/MouthAnchor endpoint | Reusable FishAI-to-terminal endpoint contract | ATO II `EquipmentRig` contract only | 🟡 EXTRACTION CANDIDATE | `FishAI.gd:246-273`; `ArthurAct2EquipmentRig.gd:246-288`; `ArthurFishingFoundation.gd:293-310` | Yes, P1 |
| P1 | Bait eligibility / encounter selection | Shared real-fish eligibility contract; species provides data | Independent local scan/matching in ATO II | 🔴 DUPLICATED AUTHORITY | `FishingSpot.gd:677-705`; `ItacimirimCarapicuEncounter.gd:476-514` | Yes, P0 |
| P1 | Size, weight, trophy | `FishAI` global size classes and per-species data | `FishAI`, with documented story-trophy override | 🟢 COMPLIANT | `FishAI.gd:160-189,198-240`; `ItacimirimCarapicuEncounter.gd:188-209` | No |
| P2 | Inventory | `GameState` | `GameState.add_fish_to_inventory` | 🟢 COMPLIANT | `GameState.gd:159-169`; `ItacimirimCarapicuEncounter.gd:829-852` | No |
| P2 | Save/progression | `SaveManager` schema v2 + `GameState` | Same singleton authority; act supplies pending narrative content | 🟢 COMPLIANT | `SaveManager.gd:76-97,286-307`; `ItacimirimEnvironment.gd:63-85`; `MareMansaCutscene.gd:118-152` | No |
| P2 | Equipment | `EquipmentRegistry` + `GameState` | Same registry/state, ATO II visual rig | 🟢 COMPLIANT | `EquipmentRegistry.gd:6-79`; `GameState.gd:74-88`; `ArthurAct2EquipmentRig.gd:143-151,321-333` | No |
| P2 | UI/presentation | Shared gameplay UI; map-specific presentation allowed | Shared HUD/runtime UI plus local prompts/labels | 🟢 COMPLIANT | `Itacimirim.tscn:267-304`; `ItacimirimCarapicuEncounter.gd:616-622,853-858` | No |
| P2 | Environment/parallax | Act content | `ItacimirimEnvironment` | 🔵 LEGITIMATE ACT DELTA | `ItacimirimEnvironment.gd:42-61,139-161` | No |
| P2 | Camera | Map-specific composition | `ItacimirimCameraController` | 🔵 LEGITIMATE ACT DELTA | `ItacimirimCameraController.gd:4-34`; `Itacimirim.tscn:254-265` | No |
| P2 | Beach traversal | Map-specific traversal | `ArthurGroundController` parameterized by Itacimirim scene | 🔵 LEGITIMATE ACT DELTA | `Itacimirim.tscn:153-165` | No |
| P2 | Bagre and Maré Mansa | Act narrative using global state/save | Environment/cutscene over `GameState`/`SaveManager` | 🔵 LEGITIMATE ACT DELTA | `ItacimirimCarapicuEncounter.gd:86-93,190-193`; `ItacimirimEnvironment.gd:63-108`; `MareMansaCutscene.gd:118-152` | No |

## 3. Detailed Findings

### CA-R1-POP-01

**Classification:** 🔴 DUPLICATED AUTHORITY

**Expected design contract.** GDD §9 and ADD §9 require the validated shared lifecycle: camera-local target, edge entry, reconcile, retirement, replenishment, preservation of uninvolved fish, and configurable coverage/extra weighting. Depth is an ATO II parameter, not a new lifecycle.

**Current implementation.** ATO I owns a camera-driven encounter manager in `FishingSpot`: `_update_local_fish_population` retires distant fish, determines camera-relevant encounters, schedules edge entries and reconciles capacity. ATO II separately loads JSON, maintains a per-species fixed slot table, reconciles every 0.25 seconds, and immediately respawns every missing slot. It has no camera-local target, retirement, or weighted-extra-slot mechanism.

**Evidence.** ATO I: `FishingSpot.gd:1345-1367` → `_reconcile_encounter_population` (`1369-1399`) → delayed spawn (`1401-1440`) and retirement (`1473-1496`). ATO II: `ItacimirimCarapicuEncounter.gd:128-181` loads and reconciles `population_size`; `_spawn_fish` (`183-245`) creates the slots. `assets/data/itacimirim_fish_encounters.json` supplies valid map data (depth-associated ranges, speed, homes), but the algorithm is local to the act.

**Risk.** Core population fixes, coverage tuning, retirement behavior, and hook-preservation changes will drift between acts. The static whole-map population also violates the documented camera-local lifecycle.

**Minimal remediation.** Extract only the ATO I local-population/reconcile contract into a shared owner with map-supplied bounds, species coverage/weights, encounter/depth profiles and an optional containment callback. Make both map owners call it; preserve Itacimirim’s geometry and four species configuration.

### CA-R1-CATCH-01

**Classification:** 🔴 DUPLICATED AUTHORITY

**Expected design contract.** GDD §16 and ADD §3/§12 define one predicate: `fish exhausted AND distance to rod <= 150 px`, tested after final frame movement. Shoreline readability may constrain the route but must not replace this rule.

**Current implementation.** ATO I owns `_is_hooked_fish_capture_ready`, exactly `fish_is_exhausted && rod_distance <= FIGHT_CAPTURE_DISTANCE`. ATO II starts an exhausted shoreline exit then permits CATCH from `claim_exhausted_catch_after_line_sync` if the fish is exhausted, exit has started and the readable body is clear of water. The ATO II predicate contains no distance-to-rod test.

**Evidence.** `FishingSpot.gd:775-798` tests the canonical predicate before/after movement. `ItacimirimCarapicuEncounter.gd:662-732` moves through a water-side target and authorizes CATCH at lines `723-732`; `ArthurFishingFoundation.gd:303-311` consumes that authorization immediately.

**Risk.** Itacimirim can capture under a different terminal condition than ATO I. Future changes to capture range or equipment cannot safely propagate, and tests/UX may falsely imply equivalent mechanics.

**Minimal remediation.** Centralize the terminal capture predicate in the fight/capture contract. Retain the ATO II water-side/clear-body logic only as a movement/landing constraint; it must deliver the fish to the same shared distance predicate.

### CA-R1-CAST-01

**Classification:** 🔴 DUPLICATED AUTHORITY

**Expected design contract.** GDD §7/§12 and ADD §8.2 require reuse of cast preview, trajectory, water entry and WAIT transition through an adapter, not a second set of equations.

**Current implementation.** `ArthurFishingFoundation` is a full ATO II state-machine implementation for AIM/CAST/WAIT. It independently calculates launch velocity, integrates gravity/drag, generates preview points, detects water entry, settles the endpoint, and controls retrieval. It does compose the shared line renderer, but it does not invoke an ATO I casting authority because none was extracted from `FishingSpot`.

**Evidence.** ATO I: `FishingSpot.gd:545-615` and `617-689`. ATO II: `ArthurFishingFoundation.gd:212-275`, `362-410`, and `466-505`. Shared constants happen to be similar (`280–720`, `900`, `.12`), which is evidence of copied behavior, not shared ownership.

**Risk.** Trajectory, water-entry, retrieval and rod-stat corrections can diverge. This directly contradicts the ADD’s prohibition on a second cast equation in the adapter.

**Minimal remediation.** Extract the validated cast lifecycle/model behind the smallest input/output contract (origin, aim, rod power, world/water constraints, endpoint policy). Keep the beach viewport/terminal-safe settle policy as ATO II configuration/callback; migrate ATO I and adapter callers without changing their approved behavior.

### CA-R1-BAIT-01

**Classification:** 🔴 DUPLICATED AUTHORITY

**Expected design contract.** GDD §14 and ADD §11/§14 require eligibility from a real fish plus species bait data, with one reservation/transition contract. The act may provide detection/depth parameters.

**Current implementation.** ATO I scans `fish_in_scene`, matches `GameState.current_bait` against `species_data.bait_preference`, changes FishAI to interested and separately commits a biting fish. ATO II independently scans its own population, repeats the bait preference condition, chooses nearest fish by map `detection_range`, and controls the bite target/reservation.

**Evidence.** `FishingSpot.gd:677-705`; `ItacimirimCarapicuEncounter.gd:476-514`; data is correctly species-owned in `assets/data/fish.json`.

**Risk.** Eligibility, duplicate reservation and bite timing fixes will become act-specific. The shared data alone does not make the selection authority shared.

**Minimal remediation.** Extract a shared candidate-selection/reservation contract over a supplied active-fish set, lure contact and map eligibility/detection callback. Keep Itacimirim’s constrained mouth-approach and detection values as map policy.

### CA-R1-CAPTURE-02

**Classification:** 🟡 EXTRACTION CANDIDATE

**Expected design contract.** The specimen transaction must use global inventory, catch ID and persistence, then map presentation/narrative may react to an immutable context.

**Current implementation.** Both acts invoke the same `GameState.add_fish_to_inventory` and `SaveManager.save_game`, so neither duplicates storage authority. Their surrounding transaction orchestration is duplicated in `FishingSpot._setup_catch` and `ItacimirimCarapicuEncounter.begin_catch/process_catch`; ATO II correctly emits `catch_committed` only after a successful save.

**Evidence.** ATO I `FishingSpot.gd:393-420`; ATO II `ItacimirimCarapicuEncounter.gd:812-875`; shared ID/inventory authority `GameState.gd:159-169`; schema persistence `SaveManager.gd:76-97`.

**Risk.** Transaction error semantics, presentation ordering and cleanup can drift, despite inventory and save remaining central.

**Minimal remediation.** Extract a small shared capture-commit service returning immutable `catch_context` (including catch ID and save result). Leave scene presentation, fish removal timing and ATO II narrative reaction in the map owners.

### CA-R1-ENDPOINT-01

**Classification:** 🟡 EXTRACTION CANDIDATE

**Expected design contract.** ADD §11 requires update order: fish pose/movement → `MouthAnchor` → terminal synchronization → line draw; during HOOK/FIGHT, line endpoint equals functional hook position equals mouth.

**Current implementation.** The contract is implemented and internally correct in ATO II: `FishAI` synchronizes its configured mouth marker; equipment shifts the top-level terminal so `HookMouthAttachment` equals that mouth; the adapter synchronizes before `_update_line`, whose endpoint comes from the terminal attachment. It is currently embedded in ATO II’s rig/adapter rather than represented as a reusable cross-act attachment contract.

**Evidence.** `FishAI.gd:246-273`; `ArthurAct2EquipmentRig.gd:246-288`; `ArthurFishingFoundation.gd:293-305,390-404`. ATO I uses a separate `hook_sprite` endpoint (`FishingSpot.gd:1652-1661`) and therefore does not consume the mouth-attachment contract.

**Risk.** The validated endpoint correction cannot automatically benefit another equipment/map implementation.

**Minimal remediation.** When the shared fishing attachment surface is next touched, formalize only `get_line_endpoint()` / `synchronize_hook_to_fish(fish)` as a shared rig contract. Keep asset pivots, hook art and natural-vs-plug presentation in `ArthurAct2EquipmentRig`.

## 4. Runtime Authority Map

```text
Fishing mechanics
├── Population → ATO I FishingSpot; ATO II ItacimirimCarapicuEncounter (duplicated)
├── Fish AI → FishAI
├── Casting → ATO I FishingSpot; ATO II ArthurFishingFoundation (duplicated)
├── Line → FishingLineSimulation
├── Hook endpoint → FishAI + ArthurAct2EquipmentRig (ATO II extraction candidate)
├── Fight rules → FishingFightRules
├── Landing/capture predicate → ATO I FishingSpot; ATO II encounter (duplicated)
├── Capture commit → GameState + SaveManager (orchestration extraction candidate)
├── Inventory → GameState
├── Save → SaveManager schema v2
└── Equipment → EquipmentRegistry + GameState

ATO II content
├── Environment → ItacimirimEnvironment
├── Camera → ItacimirimCameraController
├── Traversal → ArthurGroundController configured by Itacimirim
├── Species/depth config → fish.json + itacimirim_fish_encounters.json
├── Narrative Bagre → ItacimirimCarapicuEncounter / ItacimirimEnvironment
└── Maré Mansa → MareMansaCutscene over GameState + SaveManager
```

## 5. ATO I → ATO II Reuse Matrix

| Mechanic | Relationship | Notes |
| --- | --- | --- |
| Fish population | DUPLICATED | Separate lifecycle, not merely marine configuration. |
| Fish base AI | DIRECT REUSE | Both instantiate `Fish.tscn` / `FishAI`. |
| Marine depth/shore geometry | CONFIGURATION | JSON values and containment are map-specific. |
| Casting | DUPLICATED | Separate state/physics implementation in adapter. |
| Fishing line curve | DIRECT REUSE | Both compose `FishingLineSimulation`. |
| Mouth attachment | SHARED EXTRACTION NEEDED | Correct ATO II contract, not yet cross-act interface. |
| Bait eligibility/reservation | DUPLICATED | Per-act candidate scanning/commit logic. |
| Fight stamina/tension/resistance | DIRECT REUSE | Both call `FishingFightRules`. |
| Landing/catch predicate | DUPLICATED | ATO II replaces distance predicate with clearance transition. |
| Size/weight classes | DIRECT REUSE | Story Bagre uses a permitted override. |
| Inventory/catch IDs | DIRECT REUSE | `GameState` owns both. |
| Save/progression | DIRECT REUSE | `SaveManager` schema v2 owns persistence. |
| Equipment | DIRECT REUSE | ATO II adds visuals/content, not state authority. |
| HUD/runtime UI | DIRECT REUSE | Local labels are act presentation. |
| Environment, camera, traversal, narrative | ACT-SPECIFIC | Do not extract absent a new cross-act need. |

## 6. Minimal Remediation Plan

### P0 — Must fix before further structural development

1. **Unify population lifecycle.** Affected owners: `FishingSpot` and `ItacimirimCarapicuEncounter`. Preserve ATO I camera-local behavior and Itacimirim species/depth/shore bounds. Expected authority: one shared population reconcile service with map configuration.
2. **Unify cast lifecycle.** Affected owners: `FishingSpot`, `ArthurFishingFoundation`. Preserve timing, controls, ATO I physics and ATO II terminal-safe beach settlement. Expected authority: one shared cast model called by act adapters.
3. **Restore one capture predicate.** Affected owners: `FishingFightRules`/shared capture contract, `FishingSpot`, `ItacimirimCarapicuEncounter`, `ArthurFishingFoundation`. Preserve ATO II readable shoreline exit as routing/presentation. Expected authority: exhaustion plus shared rod-distance threshold, evaluated after movement.
4. **Unify bait candidate/reservation selection.** Affected owners: `FishingSpot`, `ItacimirimCarapicuEncounter`. Preserve each map’s active fish set, depth constraint and detection policy. Expected authority: shared selection/reservation service using species bait data.

### P1 — Fix when touching the affected system

1. **Extract capture-commit result.** Affected owners: both act controllers, `GameState`, `SaveManager`. Preserve atomic specimen ID/inventory/save ordering and all map-specific presentation. Expected authority: a shared commit operation returning immutable context.
2. **Formalize endpoint attachment.** Affected owners: `FishAI`, shared rig interface, `ArthurAct2EquipmentRig`. Preserve ATO II’s validated marker geometry and update order. Expected authority: reusable hook-to-mouth/line-endpoint contract.

### P2 — Leave as-is

- Itacimirim environment, parallax, shallow-water visibility and camera behavior.
- Flat beach traversal and scene bounds.
- Marine species data, depth bands, Bagre arming and story-trophy metadata.
- Maré Mansa presentation/reward flow, because it delegates state and persistence to shared authorities.
- Equipment rig visual calibration, including per-rod pivots and universal hook presentation.

## 7. No-Change Findings

- All ATO II fish instantiate `Fish.tscn` and use `FishAI` for base movement, facing, enter/swim/interested/biting/hooked/fleeing states, species visuals and size/weight generation.
- `FishingFightRules.advance` and `maximum_stamina` are the active shared authority for both acts’ stamina, tension, resistance cadence, release and line-break/escape values. It is not merely an ATO II adapter.
- ATO II uses the single `FishingLineSimulation` curve generator; its rod tip and terminal attachment are adapter inputs, not a second line model.
- ATO II satisfies its validated MouthAnchor invariant internally and performs sync before its line update.
- ATO II commits captures through `GameState.add_fish_to_inventory`, obtaining global monotonic `next_catch_id`, and persists through `SaveManager.save_game`; no local inventory or save file exists.
- Schema v2 carries `current_act`, `current_map_id`, unlocked/completed acts, rods, equipped rod and `pending_mare_mansa_cutscene`; restart resumes the pending cutscene through shared state.
- `MareMansaCutscene` is idempotent by checking pending state, using `GameState.unlock_rod`/`equip_rod`/`complete_act`, then saving before completion.
- `EquipmentRegistry` remains the authority for `rod_fabio`, baits and known IDs. ATO II’s rig changes rendering, not ownership.
- `FishingFightHUD` and `SharedRuntimeUI` remain shared presentation; the ATO II catch label/prompt are legitimate local feedback.

## 8. Final Recommendation

### `PROCEED AFTER TARGETED REMEDIATION`
