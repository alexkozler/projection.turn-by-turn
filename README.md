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
- `bin/lp-bar` (NDK r21e): `armv7a-linux-androideabi19-clang -O2 -fPIE -pie -s -Wl,-z,max-page-size=4096 -o bin/lp-bar
  native/bar/bar.c`, then projection.carplay-aa's `native/livepatch/strip_gnu_dynamic.py bin/lp-bar`.

## Tests

- `python3 tests/check_turn_map.py`: parses the shipped DiPO delta and checks the complete maneuver-to-arrow table and
  the merge-text selection, including the CarPlay on-ramp and change-highway vectors.
- `python3 tests/check_ar_hud.py`: runs `native/ar/ArHud.java` and `native/gate/Gate.java` against stubs for
  the AR HUD translation, side-street, distance-offset and distance-rounding vectors, and checks the DiPO/GPM
  deltas embed and call the helpers, and that Navi leaves trap frames (speed limits) alone.
- `python3 tests/check_standalone.py`: checks that the packs use only what the stock apps have or they add themselves, so
  the package works without projection.carplay-aa.
  `.github/workflows/turn-map.yml` runs these three on pull requests and on pushes to `main`, `release/**` and `fix/**`.
- `python3 -I tests/check_bar.py <host lp-bar> <automotive-service.odex>...`: applies the distance bar patch to real
  firmware files, checks that nothing else in them changes and runs the two patched methods in a small interpreter. It
  needs the firmware, so it does not run on GitHub. Host build: `cc -O2 -Wall -Wextra -o lp-bar.host native/bar/bar.c`.

## History

Moved out of [hmg_nemesis](https://github.com/xwtk/hmg_nemesis) (`NEMESIS Source/packages/projection.turn-by-turn`) at commit `41ae0bc`, with its history. Older history
(before the `Sources/` to `NEMESIS Source/` move on 2026-11-15) is in that repository.

## License

AGPL-3.0: see `LICENSE`.
