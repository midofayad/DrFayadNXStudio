import SwiftUI

/// « Utilisateurs Nintendo » (like Ounce's launcher): the game's local Horizon users (`save.users`,
/// slots 1–8, per-user saves), created/renamed/preselected by name on the game sheet instead of the
/// numeric « Profil utilisateur » row alone. All writes go through `AccountUsersLogic` (the proven
/// registry mechanism); a corrupt registry is shown and never modified.
struct UsersCard: View {
    let id: String
    @Binding var refresh: Int
    @State private var registry: AccountUsersLogic.Registry?
    @State private var corrupt = false
    @State private var active = 1
    @State private var newName = ""
    @State private var invalid = false
    @FocusState private var newFocused: Bool

    var body: some View {
        Theme.card(
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Utilisateurs Nintendo")
                Text("Chaque utilisateur garde ses propres sauvegardes. Touche un nom pour le présélectionner au lancement.")
                    .font(Theme.body(12)).foregroundStyle(Theme.dim)
                    .fixedSize(horizontal: false, vertical: true)
                if corrupt {
                    Text("Registre des utilisateurs illisible : rien n'est modifié.")
                        .font(Theme.body(12)).foregroundStyle(Theme.warn)
                } else if let registry {
                    ForEach((1...AccountUsersLogic.maxUsers).filter { registry.isRegistered($0) }, id: \.self) { slot in
                        HStack(spacing: 8) {
                            Button { select(slot) } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: slot == active ? "checkmark.circle.fill" : "circle")
                                        .font(.system(size: 16))
                                        .foregroundStyle(slot == active ? Theme.ok : Theme.dim)
                                    Text(verbatim: AccountUsersLogic.displayName(for: slot, in: registry))
                                        .font(Theme.body(14, slot == active ? .semibold : .regular))
                                        .foregroundStyle(Theme.text)
                                    Spacer(minLength: 0)
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("game-user-select-\(slot)")
                            UserRenameField(id: id, slot: slot, registry: registry) { reload(); refresh += 1 }
                        }
                    }
                    if let next = AccountUsersLogic.nextFreeSlot(in: registry) {
                        HStack(spacing: 8) {
                            TextField(AccountUsersLogic.defaultNickname(for: next), text: $newName)
                                .font(Theme.body(13)).foregroundStyle(Theme.text)
                                .autocorrectionDisabled()
                                .submitLabel(.done)
                                .focused($newFocused)
                                .onSubmit { add(next) }
                                .accessibilityIdentifier("game-user-new-name")
                                .padding(.horizontal, 12).frame(height: 36)
                                .background(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Theme.ground)
                                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(invalid ? Theme.warn : Theme.line))
                                )
                            Button { add(next) } label: {
                                Text("Ajouter un utilisateur").font(Theme.body(13, .semibold)).foregroundStyle(Theme.text)
                                    .padding(.horizontal, 12).frame(height: 36)
                                    .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Theme.tint))
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("game-user-add")
                        }
                    }
                    if invalid {
                        Text("Nom invalide (32 octets UTF-8 max, sans espace au début ou à la fin).")
                            .font(Theme.body(11)).foregroundStyle(Theme.warn)
                    }
                }
            })
        .onAppear { reload() }
        .onChange(of: refresh) { _, _ in reload() }
    }

    private func reload() {
        let reg = AccountUsersLogic.readRegistry(gameDir: Engine.gameDir(id))
        corrupt = reg == nil
        registry = reg
        active = Int(GameSettingsFile.effective(id, "user")?.value ?? "1") ?? 1
        if !(1...AccountUsersLogic.maxUsers).contains(active) { active = 1 }
    }

    private func select(_ slot: Int) {
        guard AccountUsersLogic.registerSlot(slot, in: Engine.gameDir(id)) else { reload(); return }
        GameSettingsFile.set(id, "user", String(slot))
        active = slot
        reload()
        refresh += 1
    }

    private func add(_ slot: Int) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty, !AccountUsersLogic.isValidNickname(trimmed) {
            invalid = true
            return
        }
        invalid = false
        guard AccountUsersLogic.registerSlot(slot, in: Engine.gameDir(id)) else { reload(); return }
        if !trimmed.isEmpty {
            _ = AccountUsersLogic.setNickname(trimmed, for: slot, in: Engine.gameDir(id))
        }
        newName = ""
        newFocused = false
        select(slot)
    }
}

/// Rename one registered user in place (pencil → field → done); empty clears back to « Player N ».
private struct UserRenameField: View {
    let id: String
    let slot: Int
    let registry: AccountUsersLogic.Registry
    let onDone: () -> Void
    @State private var editing = false
    @State private var text = ""
    @State private var invalid = false
    @FocusState private var focused: Bool

    var body: some View {
        if editing {
            HStack(spacing: 6) {
                TextField(AccountUsersLogic.defaultNickname(for: slot), text: $text)
                    .font(Theme.body(13)).foregroundStyle(Theme.text)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .focused($focused)
                    .onSubmit { commit() }
                    .accessibilityIdentifier("game-user-rename-\(slot)")
                    .padding(.horizontal, 10).frame(width: 150, height: 32)
                    .background(
                        RoundedRectangle(cornerRadius: 9, style: .continuous).fill(Theme.ground)
                            .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).strokeBorder(invalid ? Theme.warn : Theme.line))
                    )
                Button { commit() } label: {
                    Image(systemName: "checkmark").font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.ok)
                        .frame(width: 28, height: 28).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text("Renommer"))
            }
        } else {
            Button {
                // fresh read: the stock « Nom du profil » field may have renamed since this card loaded
                text = AccountUsersLogic.readRegistry(gameDir: Engine.gameDir(id))?.nicknames[slot]
                    ?? registry.nicknames[slot] ?? ""
                invalid = false
                editing = true
                focused = true
            } label: {
                Image(systemName: "pencil").font(.system(size: 13)).foregroundStyle(Theme.dim)
                    .frame(width: 28, height: 28).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Renommer"))
            .accessibilityIdentifier("game-user-rename-button-\(slot)")
        }
    }

    private func commit() {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty, !AccountUsersLogic.isValidNickname(trimmed) {
            invalid = true
            return
        }
        invalid = false
        editing = false
        focused = false
        _ = AccountUsersLogic.setNickname(trimmed.isEmpty ? nil : trimmed, for: slot, in: Engine.gameDir(id))
        onDone()
    }
}

/// Settings « Nom d'utilisateur Nintendo »: the global name applied at a game's launch to its first
/// user when that game has no per-game name of its own (`Shelf.goPlay`). Stored in `UIPrefs`.
struct GlobalUsernameField: View {
    @State private var text = ""
    @State private var invalid = false
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Nom d'utilisateur Nintendo").font(Theme.body(14, .medium)).foregroundStyle(Theme.text)
            Text("Utilisé pour le premier utilisateur de chaque jeu qui n'a pas déjà son propre nom. 32 octets UTF-8 max.")
                .font(Theme.body(12)).foregroundStyle(Theme.dim)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                TextField(AccountUsersLogic.defaultNickname(for: 1), text: $text)
                    .font(Theme.body(13)).foregroundStyle(Theme.text)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .focused($focused)
                    .onSubmit { commit() }
                    .onChange(of: focused) { _, isFocused in if !isFocused { commit() } }
                    .accessibilityIdentifier("global-username")
                if !text.isEmpty {
                    Button {
                        text = ""
                        invalid = false
                        UIPrefs.globalUsername = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill").font(.system(size: 14)).foregroundStyle(Theme.dim)
                            .frame(width: 28, height: 28).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text("Effacer le nom du profil"))
                    .accessibilityIdentifier("global-username-clear")
                }
            }
            .padding(.horizontal, 12).frame(height: 36)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Theme.ground)
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(invalid ? Theme.warn : Theme.line))
            )
            if invalid {
                Text("Nom invalide (32 octets UTF-8 max, sans espace au début ou à la fin).")
                    .font(Theme.body(11)).foregroundStyle(Theme.warn)
            }
        }
        .onAppear { text = UIPrefs.globalUsername ?? "" }
    }

    private func commit() {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            invalid = false
            text = ""
            UIPrefs.globalUsername = nil
            return
        }
        guard AccountUsersLogic.isValidNickname(trimmed) else {
            invalid = true
            return
        }
        invalid = false
        text = trimmed
        UIPrefs.globalUsername = trimmed
    }
}
