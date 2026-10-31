# Manifest — Maré Mansa Cutscene v2

| File | Role | Dimensions | Alpha |
| --- | --- | ---: | --- |
| `actor_plates/shot_01_fabio_presents_to_arthur_v2.png` | Wide presentation actor plate | 1672×941 | Yes |
| `actor_plates/shot_02_shared_handoff_v2.png` | Intimate shared-handoff actor plate | 1672×941 | Yes |
| `actor_plates/shot_03_emotional_reward_v2.png` | Emotional reward actor plate | 1672×941 | Yes |
| `background_layers/layer_04_clouds_overscan_v2.png` | Non-wrapping overscan cloud layer | 2400×1350 | Yes |
| `previews/shot_01_composite_preview.png` | Flattened approval preview | 1920×1080 | No |
| `previews/shot_02_composite_preview.png` | Flattened approval preview | 1920×1080 | No |
| `previews/shot_03_composite_preview.png` | Flattened approval preview | 1920×1080 | No |

## Runtime replacement map

| Rejected v1 construction | Approved v2 replacement |
| --- | --- |
| `FabioPresenting` + `ArthurReceiving` | `shot_01_fabio_presents_to_arthur_v2.png` |
| `FabioObserving` + `ArthurReceiving` + `TransferRod` | `shot_02_shared_handoff_v2.png` |
| `FabioObserving` + `ArthurRewardReaction` around a separating card | `shot_03_emotional_reward_v2.png`, with restrained UI in negative space |
| `CloudsA / CloudsB` wrapped duplicates | one centered `layer_04_clouds_overscan_v2.png`, bounded drift only |

The isolated v1 actor and rod PNGs remain valid source/history assets but are obsolete for cinematic runtime staging after v2 integration.
