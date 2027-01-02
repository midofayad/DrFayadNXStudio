# Dr.Fayad NX Studio — README (Fayad fork)

Made by Dr. Ahmed Fayad. Free for personal use only — not for sale.

## What this is

Dr.Fayad NX Studio v1.1.0 is a fork of **iBuilderNX v0.2.8 by Absenti**
(upstream commit `59ee2c84`, 2026-12-23), which builds a player's own Nintendo
Switch dumps into native ARM64 + Metal games on iPhone/iPad, on-device.
Engine: **nxnative** (seedds) + **NX2Apple** (LNPANDY et al.), MIT. Shader
translation: Ryujinx (MIT). Full credits and licence obligations: `LICENSE`
and `NOTICE.md`, kept verbatim (one Fayad copyright line added for the fork
additions).

No games, keys or firmware are included or downloaded. Use only games and
`prod.keys` dumped from your own console. Not affiliated with Nintendo or Apple.

## What changed vs upstream (v1.1.0, based on v0.2.8)

- Display name **Dr.Fayad NX Studio**, Fayad F-stripes icon, version **1.0.0**.
- **Own bundle id `dev.fayad.nxstudio`**: installs **beside** stock iBuilderNX
  with its own sandbox. Internal identifiers renamed consistently: URL scheme
  `fayadnxstudio`, UTType `dev.fayad.nxstudio.switch-archive`, BGTask ids
  `dev.fayad.nxstudio.*`, keychain services `dev.fayad.nxstudio.sftp` /
  `.engine-publishers`. Exported games carry the same prefix:
  `dev.fayad.nxstudio.game.<title id>`, and signing-identifier
  fallbacks/defaults in the Rust core and C shim are `dev.fayad.nxstudio`
  (identity strings only, no engine logic changed; games exported earlier by
  stock iBuilderNX keep their old bundle id on the device — nothing parses
  the prefix, so they are unaffected). Exported games show the game's own
  version, not the builder app version.
- User-visible "iBuilderNX" strings renamed to "Dr.Fayad NX Studio" (UI,
  notifications, Siri phrases, Files-folder references, all 9 languages).
  Diagnostic/report format identifiers, log/journal lines, comments and the
  `iBuilderNX-logs.zip` filename are deliberately left unchanged (parsers
  and tests depend on them).
- **About** section in Settings: Made by Dr. Ahmed Fayad, version,
  Absenti/iBuilderNX and nxnative/NX2Apple credits.
- **Built-in Crash Unlock All**: in Crash Team Racing Nitro-Fueled's
  « Mods et cheats » sheet, a "Dr.Fayad: Unlock All Characters" toggle
  (game v1.0.15, Build ID `1C68951840693051`). Cheat-only, applied at each
  boot, no rebuild. The unlock does not persist in the save — keep the
  toggle on. Toggle off disables it cleanly.
- Upstream report-email prefill removed (empty = you choose the recipient).
- `apps.json` (upstream SideStore source) removed — it pointed at upstream
  releases.
- CI workflow output renamed `DrFayadNXStudio-<version>.ipa` (build logic
  unchanged).
- **Storage-doubling fix**: full-export first launch links large read-only
  bundled game data in place (symlink) instead of copying it into Documents,
  with explicit APFS `clonefile` + 256 MB copy guard for the rest — never a
  silent byte copy that doubles storage; large refused clones fail with a
  split-export message. Game data >2 GiB exports split/reference by default,
  full selectable with a storage warning.
- **Pacing defaults**: Min 1f presentation, thermal throttle off,
  lighter-picture-when-hot off, Payback off, FPS Hold on, missing shaders
  Continue. Applied only when the player set nothing; explicit per-game
  choices win. A hot device keeps full rate/picture — re-enable thermal
  rows per game if needed.
- **Shader defaults**: Preparation during the game = None, Startup
  pre-compilation = 8 %, Pipeline prewarm limit = Unlimited, only when the
  player set nothing; explicit Auto/profile/`env.txt` wins.
- **MetalFX default**: Upscaling = Performance, only when the player set
  nothing; explicit choices win.
- **Nintendo user names**: « Utilisateurs Nintendo » card on the game sheet
  (add/rename/select users by name, 8 slots, per-user saves), global
  « Nom d'utilisateur Nintendo » in Settings applied at launch to slot 1
  when the game has no per-game name, and exported IPAs carry `save.users`
  so names survive export.
- **Engine logic untouched.** Rust/C changes are identity strings
  (exported-game prefix + signing-identifier defaults), the exported-game
  version stamp, their tests/fixtures, and the one `save.users`
  export-filter line.

## Install

Own bundle id `dev.fayad.nxstudio`, fresh sandbox: data does not carry over
from stock iBuilderNX automatically. Before removing stock iBuilderNX, back
up from its Files Documents folder: `prod.keys` and every save
(`Documents/games/<title id>/save`, or `SaveBackups/`). Removing the stock
app removes its sandbox — un-backed-up keys/saves are gone.

1. Install the IPA with your usual signer. The signer must preserve the
   `increased-memory-limit` entitlement or large-heap games (Crash needs
   ~3.14 GiB) may close. Note: one extra sideload slot (free Apple ID
   3-app limit, if applicable).
2. Re-import `prod.keys`, re-import and rebuild every game, re-enable
   mods/cheats (Crash Unlock All is built in — just toggle it on).
3. **Saves**: restore from your backup via Files:
   `Documents/games/<title id>/save` in the Fayad app after rebuilding that
   game; or use the app's save-backup/export routes (`SaveBackups/`, NAS
   save backup) where set up. Verify keys + save load before removing
   stock iBuilderNX.

## Building

iOS builds need macOS + Xcode 27 (see `docs/BUILDING.md`). The GitHub
Actions workflow (`.github/workflows/build-ipa.yml`, tag `v1.1.0`,
`publish=false`) builds an ldid-signed IPA as a workflow artifact when a
macOS runner is available; building on a Mac with Xcode 27 also works.
Version 1.0.0 was built and verified on device: exported Crash shows game
version 1.0.15 and its data container stays small after first launch.
