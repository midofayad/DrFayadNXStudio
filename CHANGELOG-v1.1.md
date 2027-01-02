# Dr.Fayad NX Studio — Changelog

## v1.1.0 (2027-01-02)

- **Merged iBuilderNX v0.2.8** (upstream commit `38f68f5`): shorter shader freezes,
  Pipeline preparation setting, per-game memory options, 2x camera frame generation,
  save checkpoint and guide, clearer settings, profiles for 73 more games, and many
  bug fixes. Shader chain `e2490ba328fe`: every game is rebuilt once.
- **Licence**: GPL-3.0-or-later from this version, as upstream v0.2.8 (MIT up to
  v0.2.7; see `licenses/`). Credits and notices kept.
- **Version 1.1.0** in the app, About, core and exported manifest. All fork features
  kept: branding/icon, own bundle id, About, built-in Crash Unlock All, storage
  symlink/clone fix, exported games show the game's own version, pacing/shader/
  MetalFX defaults, Nintendo user names.

## v1.0.0 (2026-12-30)

- **Version 1.0.0**: `MARKETING_VERSION` 0.1.0 → 1.0.0 (app
  `CFBundleShortVersionString`, About/Settings version rows, exported manifest `app_version`)
  and Rust workspace/crate version 0.1.0 → 1.0.0 (About core version row via
  `ibuilder_version()`). Exported games still show the game's own version.
- **MetalFX default**: Upscaling MetalFX = Performance
  (`upscaler=metalfx_performance`: `DM_PRESENT_UPSCALE=metalfx`, `DM_FX_DYNIN=1`,
  `DM_RENDER_SCALE=0.5`), only when the player set nothing; explicit Aucun/Auto/profile/env.txt
  wins, and a chosen render scale keeps its size.
- **Shader defaults**: Preparation during the game = None (`prewarm=off`),
  Startup pre-compilation = 8 % (`pso_head=8`), Pipeline prewarm limit = Unlimited
  (`pso_warm_max=0`), only when the player set nothing; explicit Auto/profile/env.txt wins.

- **Exported games show the game's own version** (from `control.nacp`, e.g. Crash
  1.0.15) instead of the builder app version; missing/unreadable version falls back
  to a neutral 1.0. Verified on device.

## v0.1.0 (2026-12-27)

Base: iBuilderNX v0.2.7 by Absenti (commit `59ee2c84`), MIT. Engine nxnative + NX2Apple (MIT).
Crash Team Racing Nitro-Fueled v1.0.15 was built in stock iBuilderNX first: unlock-all
cheat worked, race smooth, save + unlock survived reopening.

### Added
- **Built-in Crash Unlock All** toggle in Crash Team Racing's « Mods et cheats » sheet
  (title `0100F9F00C696000`, game v1.0.15, Build ID `1C68951840693051`): Pit Stop / Grand Prix
  characters, skins and items, N.Tropy, Penta Penguin, Digital N.Tropy skin. Cheat-only,
  applied at each boot, no rebuild. Keep it on — the unlock does not stay saved without it.
  New files: `ios-app/HyperCore/Engine/FayadBuiltins.swift`,
  `ios-app/HyperCore/FayadBuiltins/CTR-Unlock-All.txt` (byte-identical to the proven cheat file).
- **About** section in Settings: Made by Dr. Ahmed Fayad, version, base-app and engine credits.
- `README-Fayad.md`, this changelog.

### Changed
- Display name **Dr.Fayad NX Studio** + approved Fayad F-stripes icon ("Dr.Fayad" lower part),
  version **0.1.0** (`MARKETING_VERSION`; bundle version still a UTC timestamp at packaging).
- **Own bundle id `dev.fayad.nxstudio`** (was `dev.ibuilder.app`):
  installs **beside** stock iBuilderNX, fresh sandbox. Renamed consistently: bundleIdPrefix
  `dev.fayad`, BGTask ids `dev.fayad.nxstudio.{build.*,shaderprep,prepare.*,transfer.*}`,
  UTType `dev.fayad.nxstudio.switch-archive`, URL scheme `fayadnxstudio`, keychain services
  `dev.fayad.nxstudio.sftp` / `.engine-publishers`, SideStore pending keys, shader-bridge
  framework id, verify/usb scripts. No App Group exists. Data does not carry over:
  re-import `prod.keys`, rebuild games, copy saves via Files/`SaveBackups`.
- User-visible iBuilderNX strings → Dr.Fayad NX Studio: 61 occurrences in 24 Swift files
  (UI, notifications, Siri, Files references) and 1,110 in the 9-language localization files
  (keys renamed with the Swift literals, so translations keep matching; `check-l10n.sh` passes).
- **Exported-game bundle prefix `dev.fayad.nxstudio.game.<title id>`** (was
  `dev.ibuildernx.game.<id>`) and signing-identifier defaults/fallbacks
  `dev.fayad.nxstudio` in the Rust core, CLI and C shim. Identity strings + dependent
  tests/fixtures only — no engine logic changed. Nothing parses the old prefix
  (write-only), so games exported earlier by stock iBuilderNX keep their old bundle id
  on the device and are unaffected; new exports use the Fayad prefix.
- Report-email prefill emptied (was the upstream developer's address).
- CI artifact/IPA name → `DrFayadNXStudio-<version>.ipa`.
- `LICENSE`: Fayad copyright line added; Absenti notice and `NOTICE.md` kept verbatim.
- `README.md`: Fayad fork banner prepended; upstream text otherwise unchanged.

### Fixed
- **Storage doubling on full IPA export** (10 GB full export became 20 GB after
  first open). Player first-launch install now uses explicit
  APFS `clonefile` (the proven `BuildSlots.cloneOrCopy` guard) instead of plain
  `copyItem`, which silently fell back to a byte copy bundle→Documents. A refused clone
  copies only items ≤256 MB; larger items fail loudly with a split-export message, and
  the journal says clone or copy truthfully. Export default: game data >2 GiB ships
  split/reference by default (full still selectable, with a storage warning in the
  export sheet). Later refined: large read-only bundled files are linked in place
  (symlink) instead of cloned, so the data container stays small after first launch;
  verified on device (exported Crash container 10.85 GB → 226.9 MB).

- **Pacing defaults** (device-tested in Crash, steady 60 fps): Presentation & latency **Min 1f**,
  30 FPS thermal throttle **Off**, Lighter picture when hot **Off**, Frame-pacing
  catch-up (Payback) **Off**, Frame pacing hold **Yes**, Missing shaders during play
  **Continue**. Applied at boot via `playDefaults` only when the player set nothing
  for the row — explicit per-game choices (incl. explicit Auto presentation) and
  `env.txt` win. Trade-off: thermal/lighter off means a hot device keeps full
  picture/rate instead of protecting itself; re-enable per game if it overheats.
  Settings device-tested before being baked in as defaults.

- **Nintendo user names**: the engine registry already
  existed (`save.users`, 8 slots, per-user saves) but was buried as a numeric row.
  Now: **« Utilisateurs Nintendo » card** on the game sheet (Réglages tab) listing users
  by name — tap to preselect at launch, pencil to rename, « Ajouter un utilisateur »
  registers the next free slot with a name (32 UTF-8 bytes max); **global
  « Nom d'utilisateur Nintendo » in Settings**, applied at launch to slot 1 only when
  the game has no per-game name (never overwrites one, corrupt registry untouched);
  **exported IPA now carries `save.users`** so names/registered users survive export
  (saves themselves still stay on the device; player install already treats
  `save.*` as player-owned). Swift UI + one export-filter line in
  `crates/ibuilder-export` (not engine logic) + its test. Stock
  « Profil utilisateur » / « Nom du profil » rows kept beside the card
  (same `user` key + `save.users`
  registry, no storage conflict): the stock name field now bumps the shared
  refresh on commit/clear so the card re-reads at once instead of showing the
  old name until the sheet reopened, and the card's pencil rename starts from
  a fresh registry read.

### Removed
- `apps.json` — upstream SideStore source pointing at upstream releases.

### Deliberately unchanged
- Engine logic and engine patches: zero changes. (Player install/export-default Swift above is app logic, not engine.) Rust/C diffs are identity strings
  (exported-game prefix, signing-identifier defaults) + their tests/fixtures, plus the
  one `save.users` export-filter line above.
  (Identity scripts `verify-ipa.sh`, `usb-install.sh`, `verify-export-ipa.sh`,
  `build-shader-bridge.sh` updated to the new id.)
- Diagnostic/report format identifiers (`# iBuilderNX AIR Report v1`, `iBuilderNX-air-report.txt`,
  `iBuilderNX-logs.zip`, diagnostic headers), journal/log lines and code comments still say
  iBuilderNX — parsers, cleanup rules and tests depend on them.

### Known limits / next step
- Building needs macOS + Xcode 27, via GitHub Actions (`build-ipa.yml`,
  `publish=false`) when a macOS runner is available, or on a Mac.
- Fresh sandbox: re-import `prod.keys`, rebuild every game, restore saves manually
  (Files Documents or `SaveBackups`).
- Signer must preserve `increased-memory-limit`.
- Back up `prod.keys` + saves from stock iBuilderNX's Files Documents folder and
  verify they load in the Fayad app before removing stock — removing it deletes
  its sandbox.
