# dotfiles

My personal dotfiles managed with [Nix](https://nixos.org/) (nix-darwin + home-manager + flakes).

## Quick Start

```bash
# One-shot setup: bootstrap -> setup -> raycast snippets import
make init
```

Run `make` alone to list all targets.

`bootstrap.sh` installs Nix if needed, writes the current login name to `~/.config/dotfiles/local.nix`, and applies the `mac` flake output. Nothing machine-specific is committed: the login name is the only per-machine value, and the flake reads it through `DOTFILES_LOCAL_NIX`, which needs `--impure`. The bootstrap run enables flakes via `--extra-experimental-features`, so it works before the Nix settings are applied. It then creates `~/.ssh/id_rsa` if missing (the key `home/common/ssh.nix` authenticates with and `home/common/git.nix` signs commits with), adds the `gh` scopes for managing keys if the login lacks them, and registers the key on GitHub for both authentication and signing unless it is already registered. If the key is lost, run `make bootstrap` again.

```nix
# ~/.config/dotfiles/local.nix
{
  username = "your-user";
}
```

## Structure

```
.
├── Makefile                  # Entry point for all tasks (`make` lists targets)
├── flake.nix                 # Entry point (darwinConfigurations.mac)
├── flake.lock
├── dendrite.yaml             # Release binaries for tools nixpkgs lacks (golance, mo)
├── hosts/darwin/             # nix-darwin system config (launchd, pam, etc.)
├── home/                     # home-manager modules
│   ├── common/               # Any OS: CLI packages, zsh, git, ssh, nvim/lazygit/sheldon
│   └── darwin/               # macOS only: desktop apps, Rex, defaults
├── configs/                  # Dotfiles (symlinked via home-manager)
│   ├── nvim/                 # Neovim
│   ├── sketchybar/           # Status bar
│   ├── aerospace/            # Tiling window manager
│   ├── borders/              # Window borders
│   ├── rex/                  # Terminal multiplexer (keymap, actions)
│   ├── sheldon/              # Zsh plugin manager
│   ├── lazygit/              # Git TUI
│   ├── raycast/              # Launcher (snippets, script commands)
│   └── git/                  # Git ignore
├── packages/                 # Custom derivations (btmon, network-load) and dendrite output
└── hack/                     # Scripts behind the Makefile targets
```

To support another OS, add `home/<os>/` next to `home/common/` and an output for it in `flake.nix` that imports both.

## Daily Usage

```bash
# Apply changes after editing configs
make rebuild

# Update flake inputs, then apply (bump dendrite.yaml versions by hand, then `dendrite lock && dendrite generate`)
make update
make rebuild

# Format the Nix files
make fmt

# Raycast: push snippets.json into Raycast / save a .rayconfig backup into the repo
make raycast-import
make raycast-backup
```

Raycast operations are documented in [configs/raycast/README.md](configs/raycast/README.md).

## Key Bindings (AeroSpace)

| Action | Key |
|--------|-----|
| Focus window | `ctrl + hjkl` |
| Move window | `ctrl + shift + hjkl` |
| Resize window | `ctrl + cmd + hjkl` |
| Switch workspace | `ctrl + 1-9` |
| Move to workspace | `ctrl + shift + 1-9` |
| Toggle layout | `ctrl + t/a/f` |
| Reload config | `ctrl + shift + ;` then `esc` |

## Key Bindings (Rex)

[Rex](https://www.superlogical.com/rex/) (Rex Beta.app) is installed by hand, outside Nix. `configs/rex/init.lua` keeps Rex's cmd-based defaults (`cmd + t/w/d/k/p`, `cmd + 1-9`) and adds a leader, `cmd + j`, followed by one key:

| Action | Key after `cmd + j` |
|--------|-----|
| Focus pane | `hjkl` |
| Split down / right | `-` / `v` |
| Close pane / zoom / balance | `x` / `z` / `=` |
| New / next / previous / close tab | `c` / `n` / `p` / `shift + x` |
| Rename tab / go to tab | `,` / `1-9` |
| Previous / next session, picker | `shift + h` / `shift + l`, `s` |
| Agent activity | `a` |
| Resize mode (hjkl, `=`, `enter`/`esc` leave) | `r` |
| Move mode (hjkl, `enter`/`esc` leave) | `m` |
| lazygit (floating) | `g` |
| Reload config | `shift + r` |

`shift + enter` inserts a newline. Appearance (Acme theme, Go Mono 13pt, no ligatures, steady cursor) is written to Rex's UserDefaults by `home.activation.rexDefaults`.

## Requirements

- macOS (Apple Silicon)
- [Nix](https://nixos.org/download/) is optional for first bootstrapping
