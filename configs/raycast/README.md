# Raycast

Raycast is managed in three layers. Full declarative management is impossible
(the settings live in an encrypted DB), so each layer uses the strongest
mechanism it supports.

1. **Declarative (nix)**: installing Raycast and disabling Spotlight's
   Cmd+Space. Applied on rebuild
2. **Semi-automatic (`make raycast-import`)**: `snippets.json` is the source
   of truth, imported via a deeplink. Raycast skips identical snippets, so
   re-running it is idempotent
3. **.rayconfig (`make raycast-backup`)**: extensions, aliases/hotkeys, and
   extension preferences can only travel via export/import. Export with an
   empty passphrase; the file is an encrypted container regardless, and the
   import prompt accepts the empty passphrase

Still manual (once per new machine): first login, assigning Cmd+Space as the
hotkey, granting Accessibility permission, and importing the .rayconfig.

Note: the nixpkgs build of Raycast can lose its Accessibility permission when
an update changes the store path. Re-grant it in System Settings if that
happens.
