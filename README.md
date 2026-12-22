# Turn-by-Turn Navigation Projection

CarPlay and Android Auto directions on the cluster and HUD.

A [NEMESIS](https://github.com/xwtk/hmg_nemesis) package (`id=projection.turn-by-turn`) for the Gen5W head unit. Install it from the NEMESIS Package Store.

## Documentation

- [AR HUD Atlas](docs/ar-hud-atlas.md): protocol tables, arrow/roundabout/side-road rules, parked test catalog, photo indexes and open questions.
- [AR HUD mapping](docs/ar-hud-mapping.md): detailed frame mapping and drive evidence.

## Building

- Package zip: `python3 tools/make_nemesis_package.py <this folder> -o projection.turn-by-turn.zip` from the NEMESIS repository.
- LivePatch packs (`files/porter/`) are made with the NEMESIS porter (`porter/`, `tools/porter.sh`). The stock head-unit
  apps they are made from belong to the manufacturer and are not published (`native/porter/` stays out of git).

## Tests

- `python3 tests/check_turn_map.py`: parses the shipped DiPO delta and checks the complete maneuver-to-arrow table and
  the merge-text selection, including the CarPlay on-ramp and change-highway vectors.
- `python3 tests/check_ar_hud.py`: runs `native/ar/ArHud.java` and `native/gate/Gate.java` against stubs for
  the AR HUD translation, side-street, distance-offset and distance-rounding vectors, and checks the DiPO/GPM
  deltas embed and call the helpers, and that Navi leaves trap frames (speed limits) alone.
  `.github/workflows/turn-map.yml` runs both on pull requests and on pushes to `main`, `release/**` and `fix/**`.

## History

Moved out of [hmg_nemesis](https://github.com/xwtk/hmg_nemesis) (`NEMESIS Source/packages/projection.turn-by-turn`) at commit `41ae0bc`, with its history. Older history
(before the `Sources/` to `NEMESIS Source/` move on 2026-11-15) is in that repository.

## License

AGPL-3.0: see `LICENSE`.
