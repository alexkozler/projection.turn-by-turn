# Turn-by-Turn / AR HUD mapping

Project: `projection.turn-by-turn` (Gen5W, 2026-12-21)
Scope: source and wire mapping between the phone's navigation data, the patched
`HKMC_DiPO` / `HKMC_GPM` / `HKMC_Navi_ExSL` apps, the cluster/HUD frames, and
`epp/ArHud`.

This document is derived from the stock firmware and a local drive capture. It
does not depend on any third-party AR implementation.

See [`ar-hud-atlas.md`](ar-hud-atlas.md) for the consolidated protocol tables,
parked test catalog, mapped photo contact sheets and open questions.

## 1. Pipeline

```
iPhone iAP2 RouteGuidanceUpdate / RouteGuidanceManeuverUpdate
  -> HKMC_DiPO e/u (e/v maneuver state)
  -> NavigationCluster.updateTBTInfo(type, sideStreet, direction, distance,
       distanceError, combiSideStreet, unit, bar, barError)
       [wrapped by epp/ArHud.update]
  -> IClusterService / ClusterService$NaviCluster.updateTBTInfo
  -> MicomD TBT_INFO (func 0x04), 8-byte payload, message id 0x0c
  -> cluster / AR HUD

DiPO sendHudDist(float, int)
  -> NavigationCluster.updateTBTInfoSubInfo2C(...)
  -> MicomD TBT_SUB_INFO2 (func 0x02) -> HUD distance

HKMC_Navi_ExSL (native navigation, also runs while projection is active)
  -> NavigationCluster.updateTBTTrapInfo(...)
  -> MicomD TBT_TRAP_INFO (func 0x01)
  -> speed limit, barGraphLevel, warnings
```

Native `DisplayType` values and projection icon codes share the `displayType`
byte in the main turn frame; they are separate numeric spaces. `epp/ArHud`
converts supported projection icons (64 and up) to native types near a turn.

## 2. iAP2 maneuver fields already in stock DiPO

Parsed by `com/daudio/app/dipo/e/v` from `RouteGuidanceManeuverUpdate`. These
values are logged by stock DiPO under `CarPlay_: [ u ] ...`.

| Item | `e/v` field | Log name | Meaning |
|---:|---|---|---|
| 2 | `DL:String` | `mManeuverDescription` | maneuver/instruction text |
| 3 | `DM:I` | `mManeuverType` | iAP2 maneuver type |
| 4 | `DN:String` | `mAfterManeuverRoadName` | road after the maneuver |
| 5 | `DO:I` | `mDistanceBetweenManeuver` | integer distance between maneuvers (static route-list value; not current distance) |
| 6 | `DP:String` | `mDistanceBetweenManeuveDisplayStr` | display distance string |
| 7 | `DQ:I` | `mDistanceBetweenManeuveDisplayUnits` | display unit for `DP` |
| 8 | `DR:I` | `mDrivingSide` | driving side |
| 9 | `DS:I` | `mJunctionType` | junction type (0 = ordinary intersection; 1 = roundabout) |
| 10 | `DT:[I` | `mJunctionElementAngle[0..]` | angles of the other roads at the junction, degrees (positive = right, negative = left, 0 = straight) |
| 11 | `DU:I` | `mJunctionElementExitAngle` | angle of the route's exit road, degrees |
| 12 | `DV:I` | `mLinkedLaneGuidanceInformation` | linked lane guidance id |

`RouteGuidanceUpdate` supplies the live state:

- `mRouteGuidanceState` (0 inactive, 1 guiding, 5 reroute observed)
- `mManeuverState` (1/2/3 observed)
- `mRouteGuidanceManeuverCurrentList[]` — index of the current maneuver in the
  maneuver list
- `mDistanceToNextManeuver` — **exact metres** to the current maneuver
- `mDistanceToNextManeuverDisplayStr` / `DisplayUnits` — phone display text
- `mDistanceRemaing`, `mTimeRemaingToDestination`, destination/road names
- `mSourceName` (`Apple Maps`)

Important: `mDistanceBetweenManeuver` (item 5) is the fixed spacing between
route list entries. The live countdown is `mDistanceToNextManeuver` on
`RouteGuidanceUpdate`; DiPO converts it to the cluster unit and puts it in
`mDistance` (`mScale` = cluster unit).

## 3. DiPO input to `NavigationCluster.updateTBTInfo`

Stock DiPO logs the arguments just before calling the cluster:

```text
[RouteGuidanceUpdate] updateTBTInfo mDisplayType[0x46], mSideStreet[0],
mDirection[0.0], mDistance[426.5092], mDistanceErr[0],
mCombiSideStreet[0], mScale[3], mBarGraphLevel[0], mBarGraphLevelErr[0]
```

Wire argument order (`NavigationCluster.updateTBTInfo`):

```
(int type, int sideStreet, float direction, float distance,
 int distanceError, int combiSideStreet, int unit, int barGraphLevel,
 int barGraphLevelError)
```

`epp/ArHud.update`:

- pass-through uses `shown = Gate.adjustDistance(distance, unit)` (offset + `tbt_round`)
- converts only when `type >= 64`, `distanceError == 0`, valid unit, and
  `0 <= meters <= 457`
- on conversion sends `type = native DisplayType`, `sideStreet` from
  `sideStreets(angle)` when `tbt_sides=1` (0 otherwise; section 6.2),
  `direction` = 45° bucket, `distance = step(Gate.offsetDistance(distance, unit), unit)`
  (no `tbt_round`; section 13), `distanceError = 0`, `combiSideStreet` original,
  `unit` original, `bar = scale * 10`, `barError = 0`; frames go out only when
  changed, and `updateTBTSubInfo` carries the angle while a turn is shown
- otherwise passes all arguments through, with `shown` and bar `0` mapped to
  "none" (`-1`)

Constants: `GUIDE_METERS = 457f`; `scale = clamp(1..9, (int)(meters * 10 / 457))`;
`bar = scale * 10`.

## 4. Projection icon -> native AR type

| Projection icon | Native `DisplayType` | Direction | Meaning |
|---:|---:|---:|---|
| 65 (`0x41`) | 13 `TURN` | 0° | straight |
| 66 / 144 | 13 `TURN` | 45° | slight right |
| 67 (`0x43`) | 13 `TURN` | 90° | right |
| 68 | 13 `TURN` | 135° | sharp right |
| 69 | 13 `TURN` | 225° | sharp left |
| 70 (`0x46`) | 13 `TURN` | 270° | left |
| 71 / 145 | 13 `TURN` | 315° | slight left |
| 72 | 31 `U_TURN` | 270° | U-turn left / default RHT |
| 73 | 31 `U_TURN` | 90° | U-turn right / LHT |
| 81 (`0x51`) | 17 `EXIT_RIGHT` | 90° | exit right |
| 82 (`0x52`) | 18 `EXIT_LEFT` | 270° | exit left |
| 173 (`0xAD`) | 25 `FORK_2` | 90° | fork right |
| 174 (`0xAE`) | 25 `FORK_2` | 270° | fork left |
| 96/97/99/100/102/104/105/107 | 32 `EXIT_ROUNDABOUT_TRS_RIGHT` | 0/45/90/135/180/225/270/315° | CCW/RHT roundabout exits |
| 192/193/195/196/198/200/201/203 | 33 `EXIT_ROUNDABOUT_TRS_LEFT` | 0/45/90/135/180/225/270/315° | CW/LHT roundabout exits |

Other icons (including 86/0x56 ramp, 112-117 arrival, 172, 176) pass through.

CarPlay driving side (1.4.1): when iAP2 `mDrivingSide` is 1 (driving on the left), DiPO's `aheadIcon` picks the
right-looping U-turn 73, exit left 82 for a side-less off-ramp (iAP2 8), and the 192+ clockwise roundabout set
(the 96+ bucket + 0x60, as stock DiPO does). So the AR types above follow the driving side with no change here.
Android Auto already sends each maneuver's side; its roundabout direction comes from `tbt_roundabouts`.

## 5. Cluster wire: `TBT_INFO` (func 0x04)

`MicomD` logs frames as:

```
send_data: c => m : ff 8f 0d 01 0d 04 00 09 <8 payload bytes> <crc>
```

The 8-byte payload is packed by `ClusterService$NaviCluster.updateTBTInfo`:

| Payload byte | Field | Encoding |
|---:|---|---|
| 0 | displayType | u8: native 0x00-0x2E or projection 0x40+ |
| 1-2 | sideStreet | 16-bit big-endian, bit per junction road |
| 3 | direction | 7.5° units (0..47) |
| 4-5 | distance | 16-bit big-endian fixed value; miles use whole miles + tenths nibble |
| 6 | (unit << 4) | combiSideStreet |
| 7 | (barGraphLevel/10 << 4) | fraction nibble |

Observed frames (2026-12-21 drive):

```
15:16:30.58  ff 8f 0d 01 0d 04 00 09  0d 00 00 24 01 aa 30 25
  type=13 TURN, side=0, dir=36*7.5=270°, distance=426 ft,
  unit=3, combi=0, bar=20, frac=5
  input was 0x46 (left), 426.5092 ft, unit 3 -> converted

15:17:17.84  ... 0d 04 00 09  46 00 00 00 00 00 20 06
  type=0x46 (70) projection LEFT icon, unit=2 miles, frac=6
  input 0.6108 mi (>457 m) -> pass-through

15:17:49.82  ... 0d 04 00 09  0d 00 00 24 00 00 20 92
  type=13 TURN, dir=270°, unit=2 miles, bar=90, frac=2
  input 0.2827 mi (455 m) -> converted
```

## 6. `sideStreet` (the missing road around the arrow)

With `tbt_sides=1`, `epp/ArHud.update` fills `sideStreet` from the iPhone's
junction geometry (`DT` + `DU`, section 2); the stock DiPO call arrives with
`mSideStreet[0]`.

Observed raw geometry from the drive:

| Turn | `mJunctionElementAngle[]` | Exit angle | Notes |
|---|---|---:|---|
| Westshore Dr left | `[90]` | `-90` | other road right; exit left |
| Miller Rd right | `[-90, 0]` | `90` | other roads left + straight; exit right |
| Rowlett Rd left | `[0, 90]` | `-90` | straight + right other roads; exit left |
| Lakeview Pkwy right | `[-90, 0]` | `90` | left + straight; exit right |

`sideStreet` is confirmed by the parked service-call test (2026-12-21): type 13
`TURN`, direction 90°, 900 ft, bar 60, side `0` drew the right-turn arrow with
no roads; side `0xFFFF` drew a huge multi-lane junction; side `0x0811` drew a
4-way junction; side `0x0810` drew a T. The HUD renders one arm per set bit.

### 6.1 Arrow direction codes and roundabouts

`direction` is `angle / 7.5°`. The working implementation's turn sweep uses:

| Code | Angle | Meaning | Draws |
|---:|---:|---|---|
| `00` | 0° | straight / none / arrive | Straight |
| `03` | 22.5° | slight right on fork/ramp/merge | Gentle bend right |
| `06` | 45° | slight right | Bend right |
| `0C` | 90° | right | Right |
| `12` | 135° | sharp right | Sharp right |
| `18` | 180° | not sent for turns | Nothing on a turn; full circle on a roundabout |
| `1E` | 225° | sharp left, U-turn | Sharp left |
| `24` | 270° | left | Left |
| `2A` | 315° | slight left | Bend left |
| `2D` | 337.5° | slight left on fork/ramp/merge | Gentle bend left |

Roundabouts use a different rule: angle is the actual exit bearing minus the
approach bearing (or the modifier's angle if the map gave no bearings), snapped
to the 22.5° grid, so the code is a multiple of 3 (`00`, `03`, `06`, `09` ...
`2D`). The HUD gets `0x60 + angle / 30`, giving 12 clock positions. Codes
`09`, `0F`, `15`, `1B`, `21`, `27` occur only for roundabouts, not the turn
sweep.

### 6.2 Side-road slots and bits

One bit per 22.5° slot: `slot = round(angle / 22.5) mod 16`. Slot 8 (180°,
the road you came in on) has no bit, so slots after it shift down by one:
integer half-open ranges `[12,34)` bit 1, `[34,57)` 2, `[57,79)` 3, `[79,102)`
4, `[102,124)` 5, `[124,147)` 6, `[147,169)` 7, `169..191` omitted,
`[192,214)` 8 .. `[327,349)` 14; `349..359` and `0..11` give bit 0.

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

Rules supplied with the working implementation (2026-12-21):

1. **Exit:** always gets the bit for the slot the **arrow actually draws in**
   (the arrow's displayed angle), not the road's real bearing. This keeps the
   blue route sitting on a grey road.
2. **Other roads:** each junction road gets the bit for its own slot.
3. **Roads close to the exit:** a road within 16° of the exit is left out, so no
   second road gets drawn beside the route. (Working-implementation heuristic;
   no 16° rule was found in the reconstructed native mask builders — see §15.)

`ArHud.sideStreets(int arrowAngle)` implements the working exit-slot and 16°
rules. Native `MakeNormalSideStreet` runs `CorrectMainAngle` (±22° slot
collision and exit-angle normalization) before `SetSideStreetBit`; the
patterned path skips `CorrectMainAngle`. Native `SetSideStreetBit` uses the
route's exit angle (normalized on the normal path) and a 180°-window rule
(§15). The DiPO `e/v` parser accumulates all item-10 angles for the maneuver
before `eppRemember` calls `ArHud.remember` (stock replaced `DT` per angle).

## 7. Distance observations

- `mDistanceToNextManeuver` is exact metres: observed `983 -> 473 -> 455 -> 438
  -> 420`.
- DiPO converts it to the cluster display unit; the wire stores exact-ish
  values for metres/feet, but miles are limited by the cluster frame (whole
  miles + tenths nibble). Example: `0.2827 mi` arrives as `0x20` / frac `2`
  (0.2 mi displayed), while Apple Maps' text says 0.3 mi.
- The user-reported ~50 ft mismatch is therefore not the cluster's display
  rounding; it can be corrected with an offset on the distance passed to the
  AR frame (`NavigationCluster.updateTBTInfo`). Keep the numeric HUD distance
  separate if only the arrow/rotation is off.

## 8. Distance bar and trap frames

`updateTBTTrapInfo` is a separate path (`TBT_TRAP_INFO`, func 0x01) carrying
`barGraphLevel`, speed limit, units and warnings. `NaviTbtTrapInfo.barGraphLevel`
is a public int field; the legacy 17-int overload uses index 11.

Drive observation: **77 trap frames, all with `barGraphLevel: 0`**. Speed limits
varied `20/30/40`. Our `TBT_INFO` frames carried bar values 90 down to 10.

Stock-native capture (section 11) showed native navigation sending nonzero
trap `barGraphLevel` values matching its turn-frame bar. 1.4.0 therefore wraps
both `updateTBTTrapInfo` call sites in `HKMC_Navi_ExSL` with `epp/Trap`,
overlaying only `barGraphLevel` while the ArHud bar lease is fresh and
preserving the stock speed limit, units and warnings. The visible bar source
still needs a drive confirmation.

**Removed in 1.4.2.** The trap frame is one whole state shared by every sender, and
the cluster keeps the last frame it got. Another app (a speed-limit feeder) sends
its own trap frames with the road's limit. Navi's cached frame, re-sent every 2 s
and on each bar change, carried Navi's own `speedLimit: 0`, so the 2026-12-22 drive
lost the feeder's limit from the 457 m approach until the lease expired. The overlay
could only keep the limit by merging every sender's frame, which no patched app sees.
The cluster already draws the junction view's bar from `TBT_INFO` (seen on 1.3.x,
before the overlay existed), so turn frames carry the bar and trap frames are left
to whoever sends them.

## 9. 2026-12-21 drive capture

Capture path: `/storage/usb0/NEMESIS-logs-20261221-151537` (11m23s,
`main.log` 34.8 MB, `system.log` 15.1 MB).

Route period: `15:16:25`–`15:24:43`.

`TBT_INFO` frames: 522 total:

| Type | Count | Meaning |
|---:|---:|---|
| 13 | 310 | native `TURN` (converted) |
| 67 | 81 | projection right icon (pass-through) |
| 70 | 64 | projection left icon (pass-through) |
| 113 | 50 | projection arrival right |
| 8 | 9 | native no-route compass (all before route started) |
| 2 | 6 | direct-to-destination |
| 0 | 2 | clear / blank |

Key observations:

- Frames are approximately 1 Hz, not a continuous countdown:
  `15:16:30.58`, `15:16:31.59`, `15:16:32.57`, ...
- Duplicate frame bursts occur:
  - `15:18:26.22` and `15:18:26.28` (identical `TURN 270° / 45 ft`)
  - `15:19:49.59` clear `0`, then identical `TURN 270° / 26 ft` at
    `49.65`, `49.67`, `49.72`
- Zero-distance repeats: `TURN` at `distance 0` is sent for 2-6 s after turns
  (for example `15:16:48.60`–`15:16:49.57`, `15:17:13.84`–`15:17:16.88`).
- `isDiPOTurnByTurnMode()` is `true` during the route. Native `CoNA` logs
  `FrameCluster::updateTurnData DisplayType : (8)` every ~0.67 s, but **no
  native `DisplayType 8` TBT_INFO frames were sent while the route was
  active**. The earlier hypothetical "native nav overwrites the AR frame" is
  disproved by this capture.
- The replaying rotation is consistent with duplicate/zero-distance frames.
  (Resending at 4 Hz was tried next and withdrawn, section 13.)
- `tbt_round` was off during this capture (`/data/nemesis/epp/settings` had
  only `logging=0`).

## 10. Status after 1.4.0

1. **Smooth animation**: done differently, section 13.
2. **Side streets**: done, section 6.2; `ArHud.sideStreets` plus the DiPO parser
   accumulation.
3. **Distance offset**: done (`tbt_offset`, section 12).
4. **Trap bar**: added in 1.4.0 (`epp/Trap`, section 12), removed in 1.4.2 (section 8).
5. **Rounding separation**: done; converted turn frames use the stock steps,
   not `tbt_round`.

## 11. Stock-native reference capture (2026-12-21, after the Apple Maps drive)

Captured the same logger path with Kia's built-in navigation guiding, in
`/storage/usb0/NEMESIS-logs-20261221-151537` (later portion of the same file).

- `TBT_INFO` frames after 15:28: 228 total: 162 native `TURN`, 19 direct-to-dest,
  13 arrival, 9 `NO_ROUTE_GUIDE`/calc, 8 projection left, 7 projection right.
- Every native `TURN` had `sideStreet = 0`. The only nonzero sideStreet frames
  were type 9/3 clears with `65535`. On this US car, stock navigation does not
  provide a side-street bit reference. The iPhone `DT`/`DU` angles are the only
  source of junction geometry.
- Native navigation reused the same 16-bit `TBT_TRAP_INFO` frame with nonzero
  `barGraphLevel`, matching the `TBT_INFO` bar at the same approach
  (for example 70 -> 60 -> 50 -> 40 -> 30 -> 20 -> 10). The Apple Maps drive's
  77 trap frames all had bar 0, so the overlay is needed when the visible bar
  comes from the trap frame.

## 12. 1.4.0 implementation

- `Gate`: `tbt_offset` switch (`Off`, `-50 ft`, `-25 ft`, `+25 ft`, `+50 ft`),
  `tbt_sides` switch (`Off`, `On`; default off), `offsetDistance` /
  `adjustDistance`, and a 2.5 s freshness bar lease at
  `/data/nemesis/epp/tbt/bar` (`publishBar` writes a temp file and renames it;
  `barOverride` reads it).
- `ArHud`: the DiPO-added `e/v.eppRemember(v)` passes the junction type, road
  angles and exit angle to `ArHud.remember` and still calls the stock synthetic
  `v.a(v)` for the maneuver type. `ArHud` uses them for native `TURN` when
  `Gate.sides()`, applies the configured offset, and refreshes the bar lease on
  every phone update. Turn frames go out as in section 13.
- `Trap` (new, Navi only): wraps `HKMC_Navi_ExSL` `e/a.d([I)V` and
  `message/a.i([B)V`, overrides only `barGraphLevel` while the bar lease is
  fresh, caches both object and legacy trap frames, and re-sends them when the
  bar changes or every 2 s; restores the native bar once the lease expires.
  Send and cache operations share one lock; the caller's object bar is restored
  after each send. Speed limit and warning fields stay native.
- `scripts/post.sh` creates `/data/nemesis/epp/tbt/bar` owned by uid 1000
  (system app) mode 0644 so Navi (uid 10019) can read it.
- `sendHudDist` in DiPO/GPM calls `Gate.adjustDistance`, so the HUD number
  follows the offset/rounding setting. The turn frame uses the offset but the
  stock navigation's steps instead of `tbt_round`.
- `clearRoute` (DiPO) and `releaseGuidance` (GPM) go through `ArHud.update`, so
  they also end the native turn state.

## 13. 1.4.0 drives against Kia's own navigation (2026-12-21)

Two drives with the first 1.4.0 build (4 Hz resend), compared with the section
11 capture (Kia's navigation, 15:40-15:48). Driver's report: the distance bow
works; chevrons and HUD arrow appear suddenly instead of growing from small; no
junction roads.

| | Kia's navigation | first 1.4.0 build |
|---|---|---|
| `TBT_INFO` near a turn | 0.4-0.9/s, on change only, once 39 s apart | 3.8-4.7/s |
| identical consecutive frames | 0 of 220 | 61 of 65 in one miles band |
| distance | 0.3 mi, 0.2 mi, 900 ft, 50 ft steps, 10 ft below 50 | 322 m, 161 m, back up to 280 m, then exact feet |
| bar away from a turn | none (`f`) | 0 |
| `TBT_SUB_INFO` compass (byte 3) in a turn | the turn's angle (`23` left, `0b` right) | none (`3f`) |
| `sideStreet` | `0000` on every turn | `0000` on all 606 turns |

- The distance fault: the cluster service cuts tenths off, so `0.277 mi` went
  out as `0.2` and `0.19` as `0.1`.
- Kia rounds feet down: shown feet fit the bar's bucket in 112 of 115 frames
  (rounding to nearest: 103).
- `ArHud` now matches Kia's column in every row except `sideStreet`. Which row
  causes the sudden chevrons is not known; there is no HUD firmware to read. Not
  driven yet.
- The junction roads were lost inside `ArHud`: either `Gate.sides()` was false or
  a reflection call failed, both silent. The reflection is gone, and each new
  turn logs `EPP-TBT: turn type= angle= sides= junction= roads= exit= mask=`.
- Kia's navigation also sends functions `0x15`, `0x1c` and `0x2c` and fills all
  three `0x02` distances; projection does not. Next suspects if the chevrons
  still appear suddenly.
- Parked `service call` tests were then run on the `IClusterService` binder
  (section 14): the cluster rendered every frame; the windshield AR HUD did not
  respond while parked.

## 14. Cluster vs AR HUD and parked service-call tests (2026-12-21)

- **Same frame, no separate HUD transaction (proven from firmware):** the AR
  HUD and cluster both consume MicomD `TBT_INFO` (func `0x04`). `Navigation$Func`
  has no HUD/AR TBT frame id, and `IClusterService` has no HUD method. HUD-only
  Android APIs are settings (`USM_HUD_SET_*`, AR display mode/content selection)
  and phone/media text, not the AR arrow.
- **Driving proves the AR HUD path:** during the 1.4.0 drive the AR HUD showed
  the arrow/chevrons from the same `TBT_INFO` frames (plus `0x03`, `0x02`,
  `0x01` companion frames and guidance state). Parked `service call` sends only
  transaction `0x13` (`updateTBTInfo`) -> func `0x04`, with the car in P / 0 MPH.
  Plausible parked gates: HUD display mode not AR / Turn-by-turn content off,
  missing companion `TBT_SUB_INFO`/`TBT_SUB_INFO2`/operation/nav-alive state, or
  a HUD ECU speed/gear gate for AR arrows.
- **Passed parked tests:** transaction `0x13` showed the cluster arrow for all
  native display types `0x00..0x2E`, directions `0..315°` (45° steps), bars
  `0..100`, distances `900..0 ft`; and junction masks `0xFFFF` (multi-lane),
  `0x0811` (4-way), `0x0810` (T), single bits `0..15`, combi `1/2`.
- **Next AR HUD test (parked first):** verify Settings -> Vehicle -> Head-up
  display -> display mode = Augmented reality, HUD on, content = Turn-by-turn
  (or USM `getHUD_ModeStatus()==3`, `getHUD_Enable()`, `getHUD_TurnbyTurn()`),
  then send `TBT_INFO` plus `TBT_SUB_INFO` (txn 0x12), `TBT_SUB_INFO2C`
  (txn 0x4D), `updateOperationStatus(1)` (txn 0x19) and
  `responseNaviAliveStatus(true)` (txn 0x27). Then compare Kia's own navigation
  in P, and finally test D/brake and rolling if P alone still shows nothing.

## 15. Native firmware findings (2026-12-21; full decrypt)

Earlier reports called the native libraries unreadable. That was wrong on two
points: the OTA keys were already in hand, and the navigation `.so` files use a
different, fixed navi key/IV.

- **Image keys proven.** `image.dat`/`iv.dat` are an AES-128-CBC key/IV.
  Decrypting `new_system_package.../enc_system/enc_system.ext4` produces
  SHA-256 `5cb46d395384e66c4a96885d77d397d28df265711f0e53972bd7e3fdb35b9c0a`,
  byte-identical to the unit's `system.ext4`; `enc_boot.img` and
  `enc_recovery.img` decrypt to `ANDROID!`. The full `/system` tree was
  extracted (2,063 regular files; 7-Zip could not create 75 symlinks without a
  Windows privilege, but no regular payload is missing).
- **Navi libraries decrypted.** `sw_backup.tar`'s `enc_lib*.so` files are
  AES-128-CBC under a fixed navi key/IV separate from `image.dat`/`iv.dat`
  (the same constants are published in `Helloyunho/gen5w-utils`). Decrypted
  outputs are valid ELF: `libExSLNavi.so` 69,612,252 B (187,952 dynamic
  symbols; stripped `.symtab` but almost all code symbols remain exported),
  `libExSLAndroidJNI.so` 485,008 B, `libgnustl_shared.so` 5,649,176 B.
- **Side-road bit intervals match, with a native 180° edge window.**
  `Navi::CLUSTER::Turn::CInformation::SetSideStreetBit(int, int*, unsigned, unsigned char&)`:
  bit 0 for angle `<12` or `>=349`; bits 1..7 for
  `[12,34),[34,57),[57,79),[79,102),[102,124),[124,147),[147,169)`;
  omit `[169,192)`; bits 8..14 for
  `[192,214),[214,237),[237,259),[259,282),[282,304),[304,327),[327,349)`.
  Those half-open intervals match `ArHud.sideBit` in §6.2, except that
  `SetSideStreetBit` intercepts the inclusive 12° window around
  `angles[0]=180` (`168..192`): non-exit roads there are omitted, whereas
  `sideBit` assigns 168 to bit 7 and 192 to bit 8. An exit in the window gets
  fallback bit 7/8. No 16° rule was found in the reconstructed mask builders.
- **Side-street builders reconstructed (2026-12-21).**
  `MakeNormalSideStreet`/`MakePatternedSideStreet` build
  `int angles[30] = [180, exitAngle, otherRoadAngles...]` relative to the
  approach heading and call `SetSideStreetBit(exitIndex=1, angles, count, &out)`.
  `MakeNormalSideStreet` first runs `CorrectMainAngle`: two roads in the same
  22/23° slot keep the one closer to the slot center and push the other ±22°
  (never delete); it also normalizes the exit angle for icon direction codes
  0/6/42. `MakePatternedSideStreet` skips `CorrectMainAngle`.
  `SetSideStreetBit` derives the exit bit and direction code from that
  normalized `angles[1]`; non-exit roads in the 180° window (`168..192` incl.)
  are omitted, and an exit there gets fallback bit 7/8. **No 16°-around-exit
  exclusion was found in the reconstructed normal/patterned builders or their
  mask helpers** — `ArHud.within16` is the working-implementation heuristic,
  not native parity. Medium-confidence paths (`FindMainLinks` recursion,
  `HandleDuplicatedLink` tree merges, vertex-path `RGUGetDiffAngle`) could
  still hide additional rules. `MakeSideStreet` dispatches normal/patterned
  independent of `DisplayType` 13. Roundabouts use the separate
  `MakeSideStreet_RoundAbout` → `HandleDuplicatedLink` →
  `GetRgDirectionToSideStreetAndDirection` path.
- **Direction encoding confirmed.** `ConvertBitFlagToDirection` maps bit flags
  `0x2,0x4,0x8,0x10,0x20,0x40,0x80,0x100,0x200,0x400,0x800,0x1000,0x2000,0x4000`
  to direction codes `3,6,9,12,15,18,21,27,30,33,36,39,42,45`; no flag maps to
  `24` (180°), `0x1` returns `0`. Direction code = angle / 7.5°.
- **Frame serialization.** `FrameCluster::SetTurnData` copies
  `CLUSTER::Turn::stItem` into `CLU_PE_02_Data`; `sendTurnData` emits
  `ClusterData` keys 1000..1007 (displayType, sideStreet, direction, distance,
  unit, combi, bar, fraction). `sendTurnSubData` emits keys 5000..5009.
  Captures show on-change sends (no free-running repeater), and
  `CInformation::IsNeedUpdate()` gates the update/send path. Native
  `FrameCluster::updateTurnData DisplayType : (8)` is still logged every
  ~0.67 s with no type-8 frames sent (§9), so the log call is before or outside
  the actual send decision; exact gate placement in the call chain is unresolved.
- **Icon-ID tables are in the native binary.** `CInformation::RGIconIDToClusterDispType`
  and `FrameCluster::ConvertRGIcoidToClusterID` map native map RG icon IDs
  (0..0xB5) into the 0x40+ cluster icon space (with `IsConnectPlatform` and
  `IsSupportArrowTypeY` branches). These outputs overlap the codes projection
  apps pass as `DisplayType`; the two spaces are distinct from native low
  `DisplayType` values such as 13/17/18/25/31/32/33. Relevant targets:
  - RG34/35 → `0x56` when `IsConnectPlatform()`, else `0x58`; RG36 → `0x57`.
    `SetCaseOverPass` maps RG34/35 to native types 44/43 (overpass
    left/right). Projection 86 is a side-less ramp (`ic_ramp`); matching it to
    overpass 43/44 is an **inference from the shared 0x56 code**, to verify
    against native low types on the car (candidates 43/44, or 13 at 45°/315°).
  - RG103/114/115/105/176/110/178/109/177 → `0x70`..`0x75`. The table maps
    these RG inputs to high destination/waypoint icons 112-117; a Kia native
    capture was observed emitting 112 at 0° before the final low `ARRIVED` 3.
    Pass-through matches the observed stock behavior; only revisit if the AR
    HUD is proven silent on arrival for all 112-117.
  - RG29 → `0xAC` only when `IsConnectPlatform()`; no Gen5W `SetCase*` low
    handler was found and native captures never emitted it. Pass-through.
  - RG86/87 → `0xB0` (`SetCaseTunnelToll` handles RG86-88 and writes high
    `0xB0` with direction `0xFF`); no low equivalent. Pass-through.
  - Native map outputs contain `0xAD`/`0xAE` nowhere; projection 173/174
    FORK_2 mapping stays projection-derived.
- **Separate AR View pipeline found.** Native code also has
  `FrameRG::updateARTurnInfo` → `Navi::RG::AR::Turn::CInformation` →
  `ARGuidanceEngine::getAugmentedRealityTurnInfo/List`, plus
  `HGuidanceAugmentedRealityAdaptor` DBus methods and view flags
  (`Map_ARViewOnOff`, `Map_ViewMode_ARView`, `Cluster_ARView_Show/Hide`,
  `isARViewByTurnPoint`). Its JSON fields include `turnNode`, `laneColor`,
  `dynamicWallInfo`, `ARWrongEntryInfo`, `ARColorLaneInfo`, `inAngle`,
  `exitLinkAngle`, `remainDistance`, etc. However no Java/framework consumer of
  `getAugmentedRealityTurnInfo` exists in `/system`; the
  `CExSLAppServiceImpl::notifyAugmentedReality*` symbols are 2-byte `bx lr`
  stubs. This pipeline is not proven to feed the windshield AR HUD and must not
  be conflated with the `TBT_INFO` path observed on the car.
- **Still absent / open.** Cluster/HUD MCU renderer firmware (chevron growth,
  bitmaps, animation) is not on `E:`. The normal side-street path is
  reconstructed through `CorrectMainAngle` → `SetSideStreetBit`; the patterned
  path uses `SetSideStreetBit` directly. Remaining medium-confidence pieces
  are recursive `FindMainLinks` in the patterned path, the tree-merge branches
  of `HandleDuplicatedLink`, and the vertex-path `RGUGetDiffAngle` call. Live
  parked tests (side masks, overpass/low-type alternatives, arrival) remain
  pending: ADB had no device during this pass.
