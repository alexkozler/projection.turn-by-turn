# Turn-by-Turn / AR HUD Atlas

Working reference for the Gen5W cluster, HUD, CarPlay/Android Auto turn frames,
and the AR HUD. This is the index; the detailed protocol narrative is in
[`ar-hud-mapping.md`](ar-hud-mapping.md).

Evidence labels: **P** proven from firmware, wire captures or parked tests on
this car; **W** from the working implementation's notes/source (user-supplied
screenshots and public source); **I** inference or an untested candidate.

## 1. Sources and assets

| Item | Where |
|---|---|
| Protocol mapping, drive comparison, AR HUD vs cluster | [`ar-hud-mapping.md`](ar-hud-mapping.md) (§1–§15) |
| Junction mask photo tiles + labels | [`atlas/junction-contact.jpg`](atlas/junction-contact.jpg), [`atlas/junction-photos.csv`](atlas/junction-photos.csv) |
| Cluster icon/direction tiles + labels | [`atlas/hud-contact.jpg`](atlas/hud-contact.jpg), [`atlas/hud-photos.csv`](atlas/hud-photos.csv) |
| Latest PR / package | PR #16 (`4e4b622`), package rebuilt locally; not installed on the car |
| Raw local captures (PC temp, not committed) | `tbt-sides.log`, `tbt-baseline.log`, `stock-nav/system.log`, `tbt-evidence/` |
| Handoff notes | `C:\Users\mcrow\AppData\Local\Temp\tbt-evidence\HANDOFF.md` |
| External working source | `ch0iiih/HMG_Phone_Projection_TBT` (`PhoneJunction.java`); Open-HMG `hmgapi-wireless-cp-aa` (`CpTurns.java`); no code copied |

The two working-implementation screenshots shared on 2026-12-21 are transcribed
below as the arrow-code and slot/bit tables; original screenshot files are not
stored in the repo.

## 2. Wire and service map

* **P** Cluster service: `com.hkmc.micom.cluster` (`IClusterService`).
* **P** `updateNavigationTBTInfo` = binder transaction `19` (`0x13`) →
  `ClusterService$NaviCluster.updateTBTInfo` → MicomD **`TBT_INFO` (func `0x04`)**.
* **P** `updateNavigationTBTSubInfo` = transaction `18` (`0x12`) → **`TBT_SUB_INFO` (func `0x03`)**.
* **P** `TBT_SUB_INFO2C` = transaction `77` (`0x4D`) → **func `0x02`**.
* **P** Trap frame: **func `0x01`** (`updateTBTTrapInfo` / `updateTBTTrapInfoNew`).
* **P** No separate AR HUD frame id or transaction exists; both the cluster and
  the windshield AR HUD consume the same `TBT_INFO` family under HUD/vehicle/
  guidance gates (see §9).

`TBT_INFO` payload (8 bytes, `ff 8f 0d 01 0d 04 00 09 <8 bytes> <crc>`):

| Byte | Field | Encoding |
|---:|---|---|
| 0 | `displayType` | u8 native `0x00..0x2E` or projection `0x40+` |
| 1–2 | `sideStreet` | big-endian 16-bit road mask |
| 3 | `direction` | `angle / 7.5°` (0..47) |
| 4–5 | `distance` | big-endian short; whole unit + tenths via byte 7 low nibble |
| 6 | scale/combi | `(unit << 4) \| combiSideStreet` |
| 7 | bar/fraction | `(barGraphLevel/10 << 4) \| fraction nibble` |

Android 4.4 `service call` supports `i32`/`s16` only: pass float arguments as
`i32` bit patterns (e.g. `90.0f = 1119092736`, `900.0f = 1147207680`,
`150.0f = 1125515264`) and masks as **decimal** (hex strings parse as 0).

Parked/service-call helper examples:

```sh
# TBT_INFO: type 13 right turn, side 0, 90 deg, 900 ft, unit 3, bar 60
adb shell service call com.hkmc.micom.cluster 19 \
  i32 13 i32 0 i32 1119092736 i32 1147207680 i32 0 i32 0 i32 3 i32 60 i32 0
# TBT_SUB_INFO: 900 ft, unit 3, compass 90 deg
adb shell service call com.hkmc.micom.cluster 18 \
  i32 1147207680 i32 0 i32 3 i32 0 i32 0 i32 0 i32 0 i32 1119092736 i32 0 i32 0
# TBT_SUB_INFO2C: point 1, unit 3, 900 ft
adb shell service call com.hkmc.micom.cluster 77 \
  i32 3 i32 0 i32 900 i32 0 i32 0 i32 0 i32 0 i32 0 i32 0
# operation status 1; nav-alive true
adb shell service call com.hkmc.micom.cluster 25 i32 1
adb shell service call com.hkmc.micom.cluster 39 i32 1
# clear TBT_INFO
adb shell service call com.hkmc.micom.cluster 19 \
  i32 0 i32 0 i32 0 i32 0 i32 -1 i32 0 i32 0 i32 0 i32 -1
```

## 3. Native DisplayType values (P)

| Code | Name | Code | Name |
|---:|---|---:|---|
| `00` | NO_SYMBOL | `18` | SERVICE_ROAD_LEFT |
| `01` | NO_INFO | `19` | FORK_2 |
| `02` | DIRECT_TO_DEST | `1A` | FORK_3 |
| `03` | ARRIVED | `1B` | ROUNDABOUT_TRS_RIGHT |
| `04` | NEAR_DEST | `1C` | ROUNDABOUT_TRS_LEFT |
| `05` | ARRIVED_DEST_OFF_MAP | `1D` | SQUARE_TRS_RIGHT |
| `06` | OFF_ROAD | `1E` | SQUARE_TRS_LEFT |
| `07` | OFF_MAP | `1F` | U_TURN |
| `08` | NO_ROUTE_GUIDE | `20` | EXIT_ROUNDABOUT_TRS_RIGHT |
| `09` | CALC_ROUTE | `21` | EXIT_ROUNDABOUT_TRS_LEFT |
| `0A` | RECALC_ROUTE | `22` | PREPARE_TURN |
| `0B` | FOLLOW_STREET | `23` | PREPARE_ROUNDABOUT |
| `0C` | CHANGE_LANE | `24` | PREPARE_EXIT |
| `0D` | TURN | `25` | PREPARE_SQUARE |
| `0E` | TURN_ON_MAINROAD | `26` | PREPARE_U_TURN |
| `0F` | TURN_COMBI_1 | `27` | EXIT_RIGHT_RAMP_UP |
| `10` | TURN_COMBI_2 | `28` | EXIT_RIGHT_RAMP_DOWN |
| `11` | EXIT_RIGHT | `29` | EXIT_LEFT_RAMP_UP |
| `12` | EXIT_LEFT | `2A` | EXIT_LEFT_RAMP_DOWN |
| `13` | EXIT_RIGHT_COMBI_1 | `2B` | OVERPASS_RIGHT |
| `14` | EXIT_RIGHT_COMBI_2 | `2C` | OVERPASS_LEFT |
| `15` | EXIT_LEFT_COMBI_1 | `2D` | UNDERPASS_RIGHT |
| `16` | EXIT_LEFT_COMBI_2 | `2E` | UNDERPASS_LEFT |
| `17` | SERVICE_ROAD_RIGHT | | |

Projection icon → native conversion is in [`ar-hud-mapping.md` §4](ar-hud-mapping.md#4-projection-icon---native-ar-type).
Current `ArHud.kind()` maps icons 65–73, 81/82, 173/174 and roundabout icons
96–107 / 192–203; icons 86 (`0x56` ramp/change-highway), 112–117 (arrival), 172
and 176 pass through untouched.

## 4. Arrow codes and roundabouts (W)

From the working implementation's shared screenshot (`4CC d[3] = angle / 7.5°`):

| Code | Angle | Meaning | Draws |
|---:|---:|---|---|
| `00` | 0° | straight / none / arrive | Straight |
| `03` | 22.5° | slight right on fork/ramp/merge | Gentle bend right |
| `06` | 45° | slight right | Bend right |
| `0C` | 90° | right | Right |
| `12` | 135° | sharp right | Sharp right |
| `18` | 180° | not sent for turns | Nothing on a turn; full circle on roundabout |
| `1E` | 225° | sharp left, U-turn | Sharp left |
| `24` | 270° | left | Left |
| `2A` | 315° | slight left | Bend left |
| `2D` | 337.5° | slight left on fork/ramp/merge | Gentle bend left |

Roundabouts: angle = actual exit bearing minus approach bearing (or the
modifier's angle if no bearings), snapped to 22.5°; code is a multiple of 3
(`00`, `03`, `06`, `09` … `2D`). HUD gets `0x60 + angle / 30` = 12 clock
positions. Codes `09`, `0F`, `15`, `1B`, `21`, `27` occur only for roundabouts,
not the turn sweep.

## 5. Side-road mask (`sideStreet`) (W + P)

Slot formula: `slot = round(angle / 22.5) mod 16`. Slot 8 (180°, the approach)
has no bit; later slots shift down by one:

| Slot | Angle | Bit | Slot | Angle | Bit |
|---:|---:|---:|---:|---:|---:|
| 0 | 0° | 0 | 8 | 180° | — |
| 1 | 22.5° | 1 | 9 | 202.5° | 8 |
| 2 | 45° | 2 | 10 | 225° | 9 |
| 3 | 67.5° | 3 | 11 | 247.5° | 10 |
| 4 | 90° | 4 | 12 | 270° | 11 |
| 5 | 112.5° | 5 | 13 | 292.5° | 12 |
| 6 | 135° | 6 | 14 | 315° | 13 |
| 7 | 157.5° | 7 | 15 | 337.5° | 14 |

Exact half-open ranges used by `ArHud.sideBit`: `349..11` → bit 0;
`[12,34)` 1, `[34,57)` 2, `[57,79)` 3, `[79,102)` 4, `[102,124)` 5,
`[124,147)` 6, `[147,169)` 7; `169..191` omitted; `[192,214)` 8 through
`[327,349)` 14.

Rules supplied with the working implementation:

1. **Exit** always gets the bit for the slot the **arrow actually draws in**
   (displayed arrow angle), not the road's real bearing; keeps the blue route
   over a grey road.
2. **Other roads** each get the bit for their own slot.
3. **Roads within 16° of the exit** are omitted, so no second road is drawn
   beside the route. (Working-implementation heuristic; no 16° rule was found
   in the reconstructed native mask builders — see `ar-hud-mapping.md` §15.)

`P` Parked-car confirmation: `sideStreet=0xFFFF` → huge multi-lane junction;
`0x0811` → 4-way junction; `0x0810` → T-junction; arbitrary single bits show
individual arms.

`P` Stock DiPO `e/v` used to replace `DT` on each item-10 update; the branch's
`e/v` parser patch now accumulates all item-10 angles. `P` Kia's own US
navigation capture sent `sideStreet=0000` on every turn and `0xFFFF` only on
clear frames; a Kia capture where road borders are visibly shown is still
needed.

## 6. Parked junction-mask test catalog (P)

Run 2026-12-21 18:04:01–18:08:14 on the cluster display (P, 0 MPH; NOT the AR
HUD), 10 s/frame. Mask values were passed decimal. Full log:
`cycle.log`; mapped photos:
[`atlas/junction-contact.jpg`](atlas/junction-contact.jpg) and
[`atlas/junction-photos.csv`](atlas/junction-photos.csv).

| Frames | Values sent | Result / photos |
|---|---|---|
| 1–2 | `0x0001`, `0x0002` | no uploaded photos; reschedule |
| 3–16 | single bits `0x0004`…`0x8000` | captured `IMG_0029..0042` |
| 17–18 | `0x0810` T, `0x0811` cross | captured `IMG_0043..0044` |
| 19–20 | `0x0011`, `0x0801` | captured `IMG_0045..0046` |
| 21–22 | `0x0005`, `0x2001` | captured `IMG_0047..0048` |
| 23 | `0x2004` diagonal pair | no photo; reschedule |
| 24–25 | `0x0811` combi 1 / combi 2 | no photos; reschedule |

The first 25-frame cycle at 18:01–18:03 mistakenly passed hex strings to
`service call`, which parsed them as 0; ignore those frames. The corrected
cycle (above) used decimal.

## 7. Cluster icon / direction / bar / distance sweep (P)

Run 2026-12-21 18:14:22–18:17:08, 2 s/frame, 78 frames:
47 native `DisplayType`s at 900 ft/bar 60/direction 90°, 8 `TURN` directions
(0..315°), 11 bars (0..100), 12 distances (900..0 ft, bar 60). Log:
`hud-cycle2.log`; captured `IMG_0075..0094` map to [`atlas/hud-contact.jpg`](atlas/hud-contact.jpg)
and [`atlas/hud-photos.csv`](atlas/hud-photos.csv):

`EXIT_RIGHT`, `EXIT_LEFT`, `EXIT_RIGHT_COMBI_1` (2 photos), `SERVICE_ROAD_RIGHT`,
`SERVICE_ROAD_LEFT`, `FORK_2`, `U_TURN`, `EXIT_ROUNDABOUT_TRS_RIGHT`,
`EXIT_ROUNDABOUT_TRS_LEFT`, `OVERPASS_RIGHT`, `OVERPASS_LEFT`,
`UNDERPASS_RIGHT` (2), `UNDERPASS_LEFT`, `TURN` directions 45°, 90°, 135°, 180°,
225°.

These photos are the **instrument cluster**, not the windshield AR HUD. The
full 47-type + bar/distance sweep was not photographed; the 2 s/frame run was
too fast for complete stills.

## 8. Drive comparison: Kia navigation vs 1.4.0 (P)

Captures: `stock-nav/system.log` (projection 15:16–15:24; Kia native
15:40–15:48), `tbt-baseline.log`, `tbt-sides.log`.

| | Kia's navigation | First 1.4.0 build |
|---|---|---|
| `TBT_INFO` near a turn | 0.4–0.9/s, on change only, once 39 s apart | 3.8–4.7/s (4 Hz repeater) |
| identical consecutive frames | 0 of 220 | 61 of 65 in one miles band |
| distance | 0.3 mi, 0.2 mi, 900 ft, 50 ft steps, 10 ft below 50 | 322 m, 161 m, back up to 280 m, then exact feet |
| bar away from a turn | none (`f`) | 0 |
| `TBT_SUB_INFO` compass (byte 3) | turn angle (`23` left, `0b` right) | none (`3f`) |
| `sideStreet` | `0000` on every turn | `0000` on all 606 turns |

Current branch fixes all rows except the still-unverified CarPlay border path:
stock distance steps, on-change frames (no repeater), `TBT_SUB_INFO` angle
through `ArHud.subInfo`, bar-none, direct junction geometry and accumulated
`DT`. `tbt_round` applies to pass-through/cluster HUD distance, not converted
turn frames. Trap bar overlay (`epp/Trap`) was confirmed in the later drive:
119/147 trap wire frames carried nonzero `barGraphLevel` (vs 0/12 before both
`updateTBTTrapInfoNew` call sites were wrapped).

## 9. Cluster vs windshield AR HUD (P + I)

* **P** No separate AR HUD frame or `IClusterService` method exists; the AR HUD
  consumes the same `TBT_INFO` (`0x04`) and companion `0x03`/`0x02`/`0x01` frames.
* **P** During the moving 1.4.0 drive the AR HUD showed the arrow/chevrons from
  this path. Parked binder calls (`0x13` only) rendered on the cluster, not the
  AR HUD.
* **P** HUD settings gates exist: display mode must be Augmented reality
  (`USM_HUD_SET_*`, raw mode 3), HUD enabled, content selection Turn-by-turn
  (`USM$HUDContentSelection.TURNBYTURN=1`).
* **I** Parked absence is likely HUD mode/content, missing companion
  `TBT_SUB_INFO`/`TBT_SUB_INFO2C`/operation/nav-alive state, or a HUD ECU
  gear/speed gate (P / 0 MPH).

Next parked AR HUD test: confirm the three HUD settings, then send the full
`TBT_INFO` + `0x12` + `0x4D` + `0x19` + `0x27` sequence above; then Kia nav in P
as a control; then D/brake and rolling slowly if P stays silent.

Read-only HUD state is exposed through the USM binder service, not SQLite or the
VehicleSettings DB. Derived from `IUSMService$Stub`/`USMService` smali (not yet
run on the car):

```sh
adb shell service list | grep 'com.hkmc.micom'
adb shell service call com.hkmc.micom.usm 308   # getHUD_Type
adb shell service call com.hkmc.micom.usm 309   # getHUD_Enable (expect 1)
adb shell service call com.hkmc.micom.usm 310   # getHUD_ModeStatus (expect 3 = AR)
adb shell service call com.hkmc.micom.usm 314   # getHUD_TurnbyTurn (expect 1)
```

`HeadUpDisplayService` has no getter or `onBind` return; `VehicleSettingsDB`
is the settings catalogue, not live HUD state. Avoid unknown `IClusterService`
transactions; the parked frame set uses known txns 19, 18, 77, 25, 39.

## 10. E: firmware/package crawl (2026-12-21)

Read-only crawl of E: update packages and `C:/temp/hud-research/work`:

- **No cluster/HUD/AR-HUD MCU firmware or glyph/animation pack exists in the
  inspected E: packages.** `new_system_package...tar` contains the encrypted
  head-unit MICOM (`enc_micom/us/cvev/enc_micom_sw.bin` and CA copy), kernel,
  system, modem, GPS, FFU and VR payloads; its `update.info` has no cluster/HUD
  target. Local `work/dec_micom_us.bin` is the decrypted head-unit MICOM, not a
  cluster/HUD image. `new_extra_package...tar` is VR/TTS data only.
- `E:/NEW_TarList.txt_encrypted` is single-byte XOR (`0x11`) and lists only
  `navi_backup.tar1..9` plus `sw_backup.tar`.
- `featurexml.cfg`'s `-` entry for the cluster regulation permission is a
  removal/skip list item, not an enable flag.
- **Map guidance assets (not AR HUD):** `VIT_NA_Rendering_{LATTE,MILK,MOCHA}.hafmma`
  each hold 136 WebP images (35 day/night illustration pairs: 14 road/fork/
  merge/curve scenes, 18 destination/waypoint scenes, 3 gantries) plus 66 alpha
  masks; extracted under `%TEMP%/firmware-crawl/assets/rendering/`. No
  animation-frame metadata. `VIT_NA_3D_MODEL_SYM.hafmma` holds 57
  `lane_arrow_01..57.egs` models plus U-turn/pocket-line/non-arrow symbols; no
  chevron/AR-HUD assets.
- **Native nav (now decrypted, 2026-12-21):** readable smali/config exposes
  ADAS20 frame dispatch incl. `TBT_SUB_INFO2C` (`message/a.b`),
  `ClusterAdvancedTBTSupport` region gates in `oem_variant_resource.npkg`
  (NAM CVEV `No`, KOR `Yes`, EUR CV1 `No`/CV `Yes`, AUS CV1 `Yes`), and
  turn-geometry keys in `unit_positioninfoconfig.bin` (`DETECT_TURN_ANGLE_*`,
  `UTURN_*`, `STRAIGHT_LINK_PATTERN_ANGLE`). The `.so` files are no longer a
  blocker: the OTA image keys were already valid, and `enc_lib*.so` use a
  separate fixed navi AES key/IV; `libExSLNavi.so` is now a readable ELF with
  187,952 dynamic symbols. The sideStreet bit intervals, direction encoding,
  `FrameCluster` frame keys, icon-ID tables and the separate AR View guidance
  JSON path are recorded in [`ar-hud-mapping.md`](ar-hud-mapping.md) §15.
  `ClusterService.updateNavigationTBTSubInfo2` is a no-op; active companion
  frames are `TBT_SUB_INFO` (`0x03`) and `TBT_SUB_INFO2C` (`0x02`).
- **Extraction status:** `C:/temp/hud-research/system-work/system.ext4` is the
  full decrypted unit image; the complete `/system` tree was extracted under
  `C:/temp/hud-research/system-full` (2,063 regular files; 75 symlinks could
  not be created without Windows privileges). The 13-byte
  `navi_backup/HKMC_Navi.apk` is a placeholder, not the app. Only the separate
  cluster/HUD MCU renderer remains absent from E:.
- **Remaining native target:** native side-street builders and icon-ID tables
  are reconstructed (`ar-hud-mapping.md` §15); remaining medium-confidence
  pieces are patterned-path `FindMainLinks` recursion,
  `HandleDuplicatedLink` tree merges, and vertex-path `RGUGetDiffAngle`.
  Still inspect the numeric values in `unit_positioninfoconfig.bin` and
  `TurnCodeAngle.bin`, test `TBT_SUB_INFO2C`/companion sequence and the parked
  mask/overpass vectors on the car; no Java consumer of the `ARGuidanceEngine`
  AR JSON exists in `/system`, so its relation to the windshield HUD is still
  open.

## 11. Lane guidance (P)

Lane guidance is a separate active frame path from `TBT_INFO`:
`NavigationCluster.updateLaneInfo(byte[])` → `IClusterService.updateNavigationLaneInfo`
→ `NaviCluster.updateLaneInfo` → handler message `0x52` → TP packet
`TP_TxHandleCon_H_UCLU_193`. Native map events `0x4F(0xF1)` / `0x17ef` feed it,
and DiPO/GPM already build the raw lane frame (`applyLanes` / `sendLanes`).
Projection captures contain 908 (`tbt-sides.log`) and 688 (`tbt-baseline.log`)
`updateLaneInfo` log lines, so Apple Maps *does* push lane guidance too. The
legacy `updateTPLaneInfo`/`sendTPLaneInfo` path is a dead stub in this build.
Lane arrows are numeric/MCU-drawn icon codes, not bitmaps or the AR chevrons.

## 12. Open questions / future work

1. **Gradual turns / diagonal chevrons**: arrow codes include 22.5° and 337.5°
   gentle bends; current `ArHud.kind()` uses 45° buckets and leaves icon 86
   (ramp/change-highway) unconverted. Map `mDisplayType`, `mManeuverType`, exit
   angle and our sent `direction` for highway exits and a non-merge left turn.
2. **Gradual chevron growth**: compare first native `TURN` frame (distance, bar,
   type) and every step against Kia; check whether a prepare type or earlier
   native conversion is needed.
3. **Junction borders on CarPlay**: drive the branch build with
   `EPP-TBT: turn type= angle= sides= junction= roads= exit= mask=` logging;
   capture a Kia-nav turn where borders visibly appear and compare.
4. **Exit presence**: `DU=0` is currently indistinguishable from an absent item
   11; verify whether that affects masks.
5. **Future (not part of this PR)**: capture the preconditioning notification
   and map its frame/state.
