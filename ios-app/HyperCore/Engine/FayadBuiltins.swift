import Foundation

/// Dr.Fayad NX Studio built-ins (Fayad fork addition, v0.1.0).
///
/// Crash Team Racing Nitro-Fueled "Unlock All": the Pit Stop / Grand Prix characters, skins and
/// items only unlock while an Atmosphère cheat is active (the unlock does not persist in the
/// save), so this ships the cheat as a one-tap toggle in the game's « Mods et cheats » sheet
/// instead of making the player import a file by hand. Cheat-only: applied at each boot by the
/// existing mods chain, no rebuild, no engine or Rust change.
///
/// The bundled cheat text (`FayadBuiltins/CTR-Unlock-All.txt`) targets game v1.0.15,
/// Build ID `1C68951840693051`. On another game version the engine sets the file aside and
/// ModsSheet reports it, exactly like a hand-imported cheat for the wrong build.
enum FayadBuiltins {
    static let ctrTitleId = "0100F9F00C696000"
    static let ctrBuildId = "1C68951840693051"
    static let ctrModName = "Fayad-CTR-Unlock-All"
    /// The cheat section names inside CTR-Unlock-All.txt, in file order.
    static let ctrCheatNames = [
        "Unlock All Pit Stop Items",
        "Unlock All Ordinary Items",
        "Unlock N.Tropy",
        "Unlock Penta Pinguin",
        "Beat All Oxide Times - Digital NTropy Skin",
        "Unlock All Skins",
    ]

    static func isCrashTeamRacing(_ titleId: String) -> Bool {
        titleId.uppercased() == ctrTitleId
    }

    /// The toggle's state, read from the same mod list the sheet shows: on only when the
    /// built-in mod is enabled and every unlock cheat in it is on.
    static func ctrUnlockEnabled(in mods: [Mods.Mod]) -> Bool {
        guard let mod = mods.first(where: { $0.name == ctrModName }), mod.enabled else { return false }
        return ctrCheatNames.allSatisfy { name in mod.cheats.first(where: { $0.name == name })?.on == true }
    }

    /// Turns the built-in unlock on or off. Returns the reason when it failed.
    ///
    /// On: writes the bundled cheat text into the game's mods store
    /// (`games/<title id>/mods/Fayad-CTR-Unlock-All/cheats/<build id>.txt`, the same layout a
    /// hand import produces) and switches the mod and each cheat on through `Mods.set`.
    /// Off: switches the mod and each cheat off; the file stays, so turning it back on is
    /// instant and nothing the player imported themselves is touched.
    @discardableResult
    static func setCtrUnlock(titleId: String, on: Bool) -> String? {
        guard isCrashTeamRacing(titleId) else { return "Unlock All is only for Crash Team Racing Nitro-Fueled." }
        if on {
            guard let url = Bundle.main.url(forResource: "CTR-Unlock-All", withExtension: "txt"),
                  let data = try? Data(contentsOf: url), !data.isEmpty else {
                return "The bundled Unlock All cheat file is missing from the app."
            }
            let dir = Engine.gameDir(titleId)
                .appendingPathComponent("mods", isDirectory: true)
                .appendingPathComponent(ctrModName, isDirectory: true)
                .appendingPathComponent("cheats", isDirectory: true)
            do {
                try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
                try data.write(to: dir.appendingPathComponent("\(ctrBuildId).txt"), options: .atomic)
            } catch {
                return error.localizedDescription
            }
        }
        if let why = Mods.set(titleId: titleId, kind: "mod", mod: ctrModName, name: nil, on: on) { return why }
        for name in ctrCheatNames {
            if let why = Mods.set(titleId: titleId, kind: "cheat", mod: ctrModName, name: name, on: on) { return why }
        }
        return nil
    }
}
