# ATO II — GDD/ADD Compliance Re-Audit R2

**Audit date:** 2026-08-18  
**Scope:** read-only architectural ownership re-audit after Phase 6C-R1.1 through R1.4. Production scripts, scenes, resources, data, saves, design documents, and smoke infrastructure were not modified. This report is the only created file.

**Design authorities:** `Tempo_de_Pesca_GDD_v1.0`, `Tempo_de_Pesca_ADD_ATO_II_Itacimirim_v1.0`.  
**Baseline:** `docs/ATO_II_GDD_ADD_Compliance_Audit_R1.md`.

The audit traced active call chains rather than treating the presence of a shared class as proof. GDD §7 requires shared gameplay mechanics with map configuration; ADD §3 requires ATO II to remain an adapter/content extension rather than a private fishing implementation.

## 1. Executive Summary

All four original P0 duplicated authorities are **RESOLVED**:

- population lifecycle is executed through `FishPopulationLifecycle` by both acts;
- capture readiness is executed through `FishingFightRules.is_capture_ready(...)` by both acts;
- bait compatibility, candidate selection, and pre-hook reservation are executed through `FishBiteCandidateSelector` by both acts;
- airborne casting, including launch, gravity, drag, runtime stepping, and preview stepping, is executed through `FishingCastModel` by both acts.

No new P0 authority was introduced. The remediations remain narrow: each map still owns its environment, geometry, inputs, presentation, and local state transitions. `FishingLineSimulation`, `FishAI`, `GameState`, `SaveManager`, `EquipmentRegistry`, and `MapRegistry` remain their respective shared authorities.

The two original P1 findings remain extraction candidates rather than blockers. Capture-commit orchestration is still duplicated around the shared inventory/save owners, but does not create a second inventory or persistence authority. The validated ATO II MouthAnchor/terminal contract is still not a cross-act interface, but is internally coherent and has no demonstrated cross-act consumer requiring extraction.

**Primary answer:** yes. ATO II now extends the shared Tempo de Pesca gameplay architecture through shared mechanics plus act-owned configuration/adapters. Development may resume without another structural remediation cycle, provided future work does not reintroduce the documented forks.

## 2. R1 → R2 Findings Matrix

| Finding | R1 Status | R2 Status | Current Authority | Evidence | Action |
| --- | --- | --- | --- | --- | --- |
| `CA-R1-POP-01` | DUPLICATED AUTHORITY | **RESOLVED** | `FishPopulationLifecycle` | ATO I constructs it at `FishingSpot.gd:23` and calls prune/reconcile/schedule/retire at `1346`, `1411`, `1423`, `1499`; ATO II constructs it at `ItacimirimCarapicuEncounter.gd:52` and calls prune/reconcile/retire/schedule at `151-177`. Generic algorithms are in `FishPopulationLifecycle.gd:10-173`. | No remediation. Keep map policies outside the service. |
| `CA-R1-CATCH-01` | DUPLICATED AUTHORITY | **RESOLVED** | `FishingFightRules.is_capture_ready(...)` | Canonical predicate is `FishingFightRules.gd:14-22`. ATO I calls it at `FishingSpot.gd:815-819`; ATO II calls it inside its final claim at `ItacimirimCarapicuEncounter.gd:772-790`. `ArthurFishingFoundation.gd:305-311` can enter CATCH only after that claim. | No remediation. Preserve shoreline clearance as an additional route/presentation gate. |
| `CA-R1-CAST-01` | DUPLICATED AUTHORITY | **RESOLVED** | `FishingCastModel` | Shared launch/step/preview/reset are `FishingCastModel.gd:26-188`. ATO I calls preview/begin/step at `FishingSpot.gd:519-579`; ATO II calls begin/step/preview at `ArthurFishingFoundation.gd:222-275,361-370`. | No remediation. Keep water/world callbacks map-specific. |
| `CA-R1-BAIT-01` | DUPLICATED AUTHORITY | **RESOLVED** | `FishBiteCandidateSelector` | Compatibility/selection/reservation/validation/release are `FishBiteCandidateSelector.gd:11-81`. ATO I calls it at `FishingSpot.gd:690-734`; ATO II at `ItacimirimCarapicuEncounter.gd:523-560,613-628,918-941`. Controllers no longer read `bait_preference`. | No remediation. Preserve detection and approach as map policies. |
| `CA-R1-CAPTURE-02` | EXTRACTION CANDIDATE | **UNCHANGED** | Inventory and IDs: `GameState`; persistence: `SaveManager`; orchestration remains per act | ATO I transaction: `FishingSpot.gd:389-417`. ATO II transaction/context: `ItacimirimCarapicuEncounter.gd:870-933`. Both call `GameState.add_fish_to_inventory` (`GameState.gd:159-169`) and `SaveManager.save_game` (`SaveManager.gd:24-45`). | **KEEP DEFERRED.** Extract only when capture transaction semantics are next changed. |
| `CA-R1-ENDPOINT-01` | EXTRACTION CANDIDATE | **UNCHANGED** | ATO II: `FishAI` MouthAnchor + `ArthurAct2EquipmentRig`; ATO I: local hook endpoint | Mouth authority: `FishAI.gd:246-273`. ATO II sync: `ArthurAct2EquipmentRig.gd:248-288`; adapter sync-before-line: `ArthurFishingFoundation.gd:289-305,371-380,536-540`. | **KEEP DEFERRED.** No current cross-act requirement justifies extraction. |

## 3. Current Compliance Matrix

| Subsystem | Current authority | ATO II relationship | R2 classification | Evidence |
| --- | --- | --- | --- | --- |
| Population | `FishPopulationLifecycle` | Marine target, weights, depth, relevance, containment, spawn geometry | SHARED / COMPLIANT | `FishPopulationLifecycle.gd:10-173`; `ItacimirimCarapicuEncounter.gd:121-241` |
| FishAI | `FishAI` via `Fish.tscn` | Species data and containment only | SHARED / COMPLIANT | Both instantiate `res://scenes/Fish.tscn`: `FishingSpot.gd:92,1222`; `ItacimirimCarapicuEncounter.gd:7,234` |
| Casting | `FishingCastModel` | Input/state adapter plus beach settlement | SHARED / COMPLIANT | `FishingCastModel.gd:26-188`; both active callers cited above |
| Fishing line | `FishingLineSimulation` | Rod-tip/terminal adapter inputs | SHARED / COMPLIANT | ATO I `FishingSpot.gd:22,1666`; ATO II `ArthurFishingFoundation.gd:59,371-380` |
| Bait candidate/reservation | `FishBiteCandidateSelector` | Detection, retry, distance score, mouth approach | SHARED / COMPLIANT | `FishBiteCandidateSelector.gd:11-81`; both active callers cited above |
| Fight | `FishingFightRules` | Shoreline movement and marine presentation remain local | SHARED / COMPLIANT | ATO I `FishingSpot.gd:765-813`; ATO II `ItacimirimCarapicuEncounter.gd:647-709` |
| Capture predicate | `FishingFightRules.is_capture_ready` | Readable-body clearance is an additional ATO II prerequisite | SHARED / COMPLIANT | `FishingFightRules.gd:17-22`; `ItacimirimCarapicuEncounter.gd:772-790` |
| Capture commit | `GameState` + `SaveManager`; per-act orchestration | Builds immutable ATO II narrative context after commit/save attempt | P1 EXTRACTION CANDIDATE | `FishingSpot.gd:389-417`; `ItacimirimCarapicuEncounter.gd:870-933` |
| Endpoint/MouthAnchor | `FishAI` + ATO II EquipmentRig contract | Validated ATO II mouth/terminal/line synchronization | P1 EXTRACTION CANDIDATE / STABLE | `FishAI.gd:246-273`; `ArthurAct2EquipmentRig.gd:248-288` |
| Inventory | `GameState` | Direct reuse | SHARED / COMPLIANT | `GameState.gd:159-169`; both catch paths call it |
| Save | `SaveManager`, schema v2 | Direct reuse, including pending cutscene state | SHARED / COMPLIANT | `SaveManager.gd:3,24-97,143-187,287-309` |
| Equipment | `EquipmentRegistry` + `GameState` | ATO II rig is visual/geometry adapter | SHARED + ACT PRESENTATION | `EquipmentRegistry.gd:6-79`; `GameState.gd:59-88,191-217`; `ArthurAct2EquipmentRig.gd:143-151` |
| Map routing | `MapRegistry` | `itacimirim` is registered content | SHARED / COMPLIANT | `MapRegistry.gd:4-83`; callers in `Main.gd`, `Intro.gd`, `SharedRuntimeUI.gd` |
| UI | Shared HUD/runtime UI plus local prompts | Local catch/tutorial presentation | SHARED + ACT PRESENTATION | `FishingFightHUD`, `SharedRuntimeUI`, Itacimirim scene/controller labels |
| Environment | `ItacimirimEnvironment` | Parallax, particles, narrative trigger | LEGITIMATE ACT DELTA | `ItacimirimEnvironment.gd:42-178` |
| Camera | `ItacimirimCameraController` | Beach/underwater composition | LEGITIMATE ACT DELTA | `ItacimirimCameraController.gd:16-42` |
| Traversal | `ArthurGroundController` | Flat beach traversal and fishing lock | LEGITIMATE ACT DELTA | `ArthurGroundController.gd:22-84` |
| Narrative/cutscene | Encounter narrative policy + `ItacimirimEnvironment` + `MareMansaCutscene` | Bagre arming, pending cutscene, Maré Mansa reward | LEGITIMATE ACT DELTA | `ItacimirimCarapicuEncounter.gd:89-93,147-159,236-240`; `ItacimirimEnvironment.gd:63-108`; `MareMansaCutscene.gd:118-165` |

## 4. Runtime Authority Map

```text
Shared gameplay mechanics
├── Population lifecycle → FishPopulationLifecycle
│   ├── ATO I input → camera-relevant encounters/channels + Dique spawn geometry
│   └── ATO II input → marine target/coverage/weights + depth/shore geometry
├── Fish behavior → FishAI / Fish.tscn
├── Casting → FishingCastModel
│   ├── ATO I policies → world boundary/restitution + Dique surface crossing
│   └── ATO II policies → beach bounds + terminal-safe underwater settlement
├── Fishing line → FishingLineSimulation
├── Bait candidate/reservation → FishBiteCandidateSelector
│   ├── ATO I policy → hook radius/distance score
│   └── ATO II policy → detection/retry/distance + marine mouth approach
├── Fight state/rules → FishingFightRules.advance / maximum_stamina
├── Capture readiness → FishingFightRules.is_capture_ready
├── Inventory/catch identity → GameState
├── Persistence/schema v2 → SaveManager
├── Equipment IDs/state → EquipmentRegistry + GameState
└── Map routing → MapRegistry

ATO I
└── FishingSpot → controller state, boat/input, Dique geometry, presentation,
    underwater lure behavior, local population configuration, catch presentation

ATO II
├── ArthurFishingFoundation → terrestrial fishing adapter/state/presentation
├── ItacimirimCarapicuEncounter → marine policies, approach, shoreline routing,
│   capture presentation, Bagre policy
├── ItacimirimEnvironment → environment and narrative orchestration
├── ItacimirimCameraController → map camera
├── ArthurGroundController → beach traversal
├── ArthurAct2EquipmentRig → rod/terminal visual geometry
└── MareMansaCutscene → act-specific narrative reward over shared state/save
```

### Active ownership traces

1. **Capture:** `ArthurFishingFoundation._process_fight` synchronizes terminal/line, asks `claim_exhausted_catch_after_line_sync`, and only then enters CATCH. The claim requires exhausted state, exit start, readable-body clearance, and the shared distance predicate. Shoreline clearance cannot authorize CATCH by itself.
2. **Population:** both maps retain their own `fish_in_scene` reference arrays, but pruning, retirement decisions, coverage/deficit allocation, delayed requests, pending counts, and replenishment tests go through their per-map `FishPopulationLifecycle` instance. These arrays are adapter-owned active references, not competing global registries.
3. **Bait:** `reserve_best` validates an existing reservation before scanning active references, checks the sole production compatibility rule, applies map callbacks, ranks candidates, and stores one reservation. `selected_fish`/`_hooked_fish` become encounter/hook ownership after the selector releases the pre-hook reservation; they are not parallel reservation authorities.
4. **Cast:** both preview and runtime call the same `FishingCastModel._step_values` integration. Controllers only supply constraints/contact settlement and copy model outputs into their existing presentation/retrieval state.

## 5. Residual Duplication / Dead Code

| Residual | Runtime status | Classification | Assessment |
| --- | --- | --- | --- |
| `FishData.get_random_species(bait_type)` at `FishData.gd:71-99` still filters species records by `bait_preference` | No production caller found | **Harmless residual / cleanup candidate** | It does not operate on active fish or reserve a candidate, so it is not an active authority. Its old API could invite a future bypass of `FishBiteCandidateSelector`; document/deprecate when FishData is next touched, but no cleanup is required before feature work. |
| `FishingSpot._update_fight_resistance_state` and `_get_fight_resistance_duration` at `FishingSpot.gd:1008-1022`, plus their old duration/rate constants | No call to `_update_fight_resistance_state`; active fight calls `FishingFightRules.advance` | **Harmless dead code / cleanup candidate** | Low runtime risk, modest maintenance ambiguity. Do not confuse it with active duplicated fight ownership. |
| `ArthurFishingFoundation._apply_ato_2_preview_water_contact` preserves an unsnapped final preview dot only for the legacy no-equipment path | Active policy wrapper; no ballistic equation | **Harmless policy delta** | The active Itacimirim equipment path shares runtime settlement. This is a documented presentation exception, not a second cast model. |
| Controller fields mirror cast model position/velocity | Active presentation/retrieval state | **Not duplication** | Airborne values originate from `FishingCastModel`; controllers require them after water contact for line, terminal, and retrieval behavior. |
| `selected_fish` and `_hooked_fish` remain in controllers | Active post-selection encounter ownership | **Not duplication** | The selector owns pre-hook reservation; hook/fight ownership must persist after selector release. No two active reservation claims are created. |

No callable old population implementation, controller-local bait compatibility loop, controller-local airborne cast equation, or alternate terminal capture predicate was found in the production paths.

## 6. Shared-Service Boundary Review

### FishPopulationLifecycle — appropriately narrow

Owns pruning, retirement filtering, target/coverage allocation, weighted extras, channel deficits, delayed scheduling, pending counts, replenishment checks, and trimming. It does not implement swimming, species behavior, depth, camera relevance, shoreline containment, or spawn geometry. Calling `queue_free` only after map relevance/protection callbacks is within lifecycle ownership.

### FishBiteCandidateSelector — appropriately narrow

Owns bait compatibility, selectable-state validation, ranking, one pre-hook reservation, validation, and release. It does not move fish, animate bites, calculate mouth approach, transition controller phases, or inspect scene trees.

### FishingCastModel — appropriately narrow

Owns normalized power, launch velocity, gravity/drag integration, cast state, preview sampling, stepping, result, and reset. It has no map names, camera, player state, animation, line rendering, fish search, or bait logic. Environment behavior enters through two narrow policies.

### FishingFightRules — appropriately narrow

Owns stamina/tension/resistance progression, shared limits, maximum stamina, and capture readiness. Controllers own movement and presentation. ATO II shoreline routing is additive and cannot bypass `is_capture_ready`.

### FishingLineSimulation — appropriately narrow

Owns line curve generation from supplied endpoints and phase inputs. It neither advances casting nor chooses endpoints. Both acts render its returned points.

No concrete scope creep was found in these services.

## 7. Deferred P1 Assessment

### CA-R1-CAPTURE-02 — KEEP DEFERRED

The orchestration remains duplicated: both acts gather specimen values, call `GameState.add_fish_to_inventory`, save, present feedback, and remove the fish. This still creates maintenance risk around error handling and transaction ordering. Practical risk is currently moderate-to-low because:

- inventory identity and mutation are centralized in `GameState`;
- persistence is centralized in `SaveManager` schema v2;
- ATO II captures immutable narrative context before cleanup;
- P0 capture authorization is now shared and no longer compounds commit divergence.

Schedule extraction when capture transaction behavior, failure rollback, or another act is introduced. Do not block current ATO II feature development solely for architectural symmetry.

### CA-R1-ENDPOINT-01 — KEEP DEFERRED

ATO II's MouthAnchor/HookMouthAttachment pipeline is validated and internally authoritative. ATO I uses a simpler hook sprite and currently has no requirement for the ATO II equipment attachment surface. Extracting a cross-act interface now would introduce abstraction without a demonstrated second consumer. Schedule only when another rig/map needs mouth synchronization or when ATO I is deliberately migrated to the same endpoint contract.

Neither P1 finding should be promoted to P0 on current evidence.

## 8. No-Change / Protected Areas

Upcoming feature work should not reopen these validated areas without a concrete requirement:

- `FishPopulationLifecycle` ownership or existing ATO I/ATO II population tuning;
- `FishAI` base state machine, size/weight behavior, and MouthAnchor calibration;
- `FishingCastModel` airborne constants/order or `FishingLineSimulation` curve authority;
- `FishBiteCandidateSelector` compatibility/reservation contract or species bait balance;
- `FishingFightRules` stamina/tension/capture readiness;
- ATO II terminal-safe shoreline settlement and readable-body exit routing;
- `GameState` inventory/catch IDs and `SaveManager` schema v2 persistence;
- `EquipmentRegistry` IDs and `GameState` equipment ownership;
- `MapRegistry` routing;
- Itacimirim environment, camera composition, flat traversal, marine depth/containment;
- Bagre narrative arming, immutable catch context, pending Maré Mansa cutscene, and idempotent reward;
- shared HUD/runtime UI versus legitimate local labels;
- GDD/ADD solely to mirror implementation details already covered by their contracts.

The two cleanup candidates in §5 are not prerequisites for feature development and should not trigger a broad refactor.

## 9. Final Recommendation

### `PROCEED WITH ATO II DEVELOPMENT`

Tempo de Pesca can continue ATO II feature development with GDD/ADD compliance enforced through shared mechanics and act-specific configuration. All original P0 authority forks are removed from active runtime ownership, no replacement P0 was introduced, and the remaining P1 items are bounded, stable deferrals rather than evidence of a second fishing architecture.
