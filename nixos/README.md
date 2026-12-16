# NixOS Configuration

Flake-based NixOS config using [flake-parts](https://github.com/hercules-ci/flake-parts) +
[import-tree](https://github.com/vic/import-tree) for automatic module discovery, and
standalone [home-manager](https://github.com/nix-community/home-manager) for user-level configuration.

---

## How It Fits Together

```
flake.nix
 ├─ inputs ─────────────── nixpkgs (26.11), nixpkgs-unstable, home-manager, flake-parts,
 │                         import-tree, claude-code, finna, noctalia, nixos-vscode-server,
 │                         unifi-os-server
 │
 ├─ import-tree ./system ─ every .nix file under system/ is a flake-parts module
 │     ├─ system/**            → flake.nixosModules.<name>   (NixOS modules)
 │     └─ system/home/home.nix → flake.lib.{mkHome,mkHomesFor} + homeConfigurations option
 │
 ├─ flake.nixosConfigurations ── mkHost "<host>" [ modules... ]
 │     = chosen nixosModules / external modules
 │     + hosts/<host>/hardware-configuration.nix
 │     + hosts/<host>/configuration.nix        (host-specific settings)
 │     + { networking.hostName = "<host>"; }
 │
 └─ flake.homeConfigurations ── mkHomesFor "<host>" [ users... ]
       = "<user>@<host>" → hm/users/<user>/<host>.nix
                             └─ imports ./default.nix (base profile)
                             └─ imports hm/modules/** (shell, programs, desktop)
```

### 1. Flake (`flake.nix`)

The single entry point. It declares the inputs, calls `flake-parts.lib.mkFlake`, and
pulls in everything under `system/` with `import-tree`. It is also the one place that
decides **which hosts exist, which modules each host gets, and which users each host has**:

```nix
flake.nixosConfigurations = {
  kratos = mkHost "kratos" [ m.system-core m.synology-nfs m.sway ... ];
  atlas  = mkHost "atlas"  [ m.system-core m.auto-upgrade inputs.unifi-os-server.nixosModules.unifi-os-server ... ];
};

flake.homeConfigurations =
  mkHomesFor "kratos" ["erik" "maria"]
  // mkHomesFor "atlas" ["erik"];
```

`mkHost` adds the host's `hardware-configuration.nix` and `configuration.nix` and sets
`networking.hostName` from the name, so the hostname is written exactly once.

### 2. System modules (`system/`)

Every file here is a **flake-parts module** that exports a NixOS module:

```nix
{ ... }: {
  flake.nixosModules.sway = { pkgs, ... }: {
    programs.sway.enable = true;
    # ...
  };
}
```

A module applies to a host as soon as it is listed in that host's `mkHost` call;
there are no separate `enable` flags. To turn a module off, remove it from the list.

| Module | File | Contents |
|--------|------|----------|
| `system-core` | `system/base/system-core.nix` | Shared by every host: nix settings, GC, bootloader, tailscale, CLI tools |
| `synology-nfs` | `system/base/synology-nfs.nix` | NAS mounts under `/mnt/Synology` |
| `auto-upgrade` | `system/base/auto-upgrade.nix` | Nightly pull + update + switch |
| `localization_swe` | `system/locale/localization_swe.nix` | Timezone, keymap, locale |
| `sway` | `system/desktop/sway.nix` | Sway + portals |
| `plasma6` | `system/desktop/plasma6.nix` | KDE Plasma 6 |
| `sddm` | `system/desktop/sddm.nix` | SDDM, default session sway |
| `removable-media` | `system/desktop/removable-media.nix` | udisks2, gvfs, NTFS/exFAT |
| `steam` | `system/gaming/steam.nix` | Steam (not used by any host right now) |
| `languagetool` | `system/programs/languagetool.nix` | LanguageTool server on 127.0.0.1:8010 |

`system/home/home.nix` is the odd one out: instead of a NixOS module it defines
`flake.lib.mkHome` / `flake.lib.mkHomesFor` and declares the `flake.homeConfigurations`
option so several modules can contribute to it.

### 3. Hosts (`hosts/<host>/`)

Plain NixOS modules (not flake-parts). `configuration.nix` holds host-specific settings
(kernel, networking, services, users, `stateVersion`); `hardware-configuration.nix` is the generated hardware file.

### 4. Home-manager (`hm/`)

Home-manager runs **standalone** (not as a NixOS module), so `home-manager switch`
works without sudo. `mkHome` builds each configuration with:

- `pkgs` — stable nixpkgs with `allowUnfree`
- `extraSpecialArgs`: `pkgs-unstable`, `claude-code`, `finna`, `noctalia`

Each `<user>@<host>` configuration is loaded from `hm/users/<user>/<host>.nix`, which
imports the user's `default.nix` base profile and whatever shared modules from
`hm/modules/` that host needs:

| Profile | Contents |
|---------|----------|
| `hm/users/erik/default.nix` | bash, fzf, git, zoxide, vim, nano, cursor theme |
| `hm/users/erik/kratos.nix` | + alacritty, neovim, vscode, firefox, sway, noctalia, finna, gameshell, desktop apps |
| `hm/users/erik/atlas.nix` | + neovim, atuin, docker-compose, claude-code |
| `hm/users/maria/default.nix` | bash, nano |
| `hm/users/maria/kratos.nix` | + firefox |

`hm/` deliberately lives **outside** `system/` so import-tree does not try to load these
plain HM modules as flake-parts modules.

### 5. Local packages (`pkgs/`)

Packages not in nixpkgs, built with `callPackage` from the HM module that uses them
(for example `hm/modules/programs/gameshell.nix` → `pkgs/gameshell`).

---

## Directory Structure

```
nixos/
├── flake.nix                        # Inputs, host list (mkHost), home list (mkHomesFor)
├── flake.lock                       # Pinned input versions
├── setup.sh                         # One-time: symlink flake.nix into /etc/nixos
├── scripts/
│   └── rebuild-nixos                # Edit → format → rebuild → notify
├── hosts/                           # One directory per machine
│   ├── kratos/
│   │   ├── configuration.nix
│   │   ├── hardware-configuration.nix
│   │   └── crow-local.pem
│   └── atlas/
│       ├── configuration.nix
│       └── hardware-configuration.nix
├── pkgs/
│   └── gameshell/                   # Local package (default.nix + launcher.sh)
├── system/                          # Flake-parts modules (auto-imported by import-tree)
│   ├── base/                        # system-core, synology-nfs, auto-upgrade
│   ├── desktop/                     # sway, plasma6, sddm, removable-media
│   ├── gaming/                      # steam
│   ├── home/home.nix                # mkHome / mkHomesFor + homeConfigurations option
│   ├── locale/                      # localization_swe
│   └── programs/                    # languagetool
└── hm/                              # Home-manager config (NOT auto-imported)
    ├── users/
    │   ├── erik/{default,kratos,atlas}.nix
    │   └── maria/{default,kratos}.nix
    └── modules/
        ├── shell/                   # bash, git, fzf, zoxide
        ├── programs/                # alacritty, neovim, vim, vscode, nano, firefox, finna, gameshell
        └── desktop/                 # sway, noctalia (+ noctalia-plugins/)
```

**Key rule**: new `.nix` files must be **`git add`ed** before rebuilding — flakes (and
import-tree) only see tracked files.

---

## Updating the System

### Quick rebuild (interactive)

```sh
cd ~/dotfiles/nixos
./scripts/rebuild-nixos
```

Opens `hosts/$HOSTNAME/configuration.nix` in `$EDITOR`, formats with alejandra, rebuilds,
and sends a desktop notification on success.

### Manual rebuild

```sh
cd ~/dotfiles/nixos
sudo nixos-rebuild switch --flake .#kratos
```

### Update home-manager only (no sudo)

```sh
cd ~/dotfiles/nixos
home-manager switch --flake .#erik@kratos
```

### Update flake inputs

```sh
cd ~/dotfiles/nixos
nix flake update           # Update all inputs
nix flake update nixpkgs   # Update a single input
sudo nixos-rebuild switch --flake .#kratos
```

### Roll back after a bad update

```sh
sudo nixos-rebuild switch --rollback   # Revert to previous NixOS generation
home-manager generations               # List HM generations, then run the
                                       # activate script of the one you want
```

### Atlas auto-update

Atlas includes the `auto-upgrade` module. Every night around 04:00 (with up to 30 min
random delay, and missed runs caught up) it:

1. resets `flake.lock` and runs `git pull --ff-only` as erik,
2. runs `nix flake update` for every input except `unifi-os-server` (UniFi upgrades are manual),
3. runs `nixos-rebuild switch`, then `home-manager switch` for `erik@atlas`.

The updated `flake.lock` stays on Atlas and is never committed. If Atlas has local
commits or edits, the pull fails and nothing is rebuilt.

```sh
systemctl list-timers nixos-upgrade    # Next scheduled run
sudo systemctl start nixos-upgrade     # Run now
journalctl -u nixos-upgrade -f         # Follow the log
```

---

## Adding Packages

| Where | What to edit |
|-------|-------------|
| System-wide (all hosts, all users) | `system/base/system-core.nix` |
| Your user packages (desktop) | `hm/users/erik/kratos.nix` → `home.packages` |
| Your user packages (server) | `hm/users/erik/atlas.nix` → `home.packages` |
| Unstable packages | Use `pkgs-unstable.<name>` in HM files (passed via `extraSpecialArgs`) |

---

## Adding a New System Module

1. Create a `.nix` file anywhere under `system/` exporting `flake.nixosModules.<name>`
2. `git add` it
3. Add `m.<name>` to the host's `mkHost` list in `flake.nix`

```nix
{ ... }: {
  flake.nixosModules.my-module = { pkgs, ... }: {
    # ...
  };
}
```

## Adding a New Host

1. Create `hosts/<host>/` with `configuration.nix` and `hardware-configuration.nix`
   (`nixos-generate-config --show-hardware-config`)
2. Add `<host> = mkHost "<host>" [ ... ];` to `flake.nixosConfigurations`
3. For each user, create `hm/users/<user>/<host>.nix` (importing `./default.nix`) and add
   `mkHomesFor "<host>" ["<user>"]` to `flake.homeConfigurations`
4. `git add` the new files and rebuild with `--flake .#<host>`

---

## Hosts

| Host | Description | NixOS release | `stateVersion` |
|------|-------------|---------------|----------------|
| `kratos` | Desktop: Sway + noctalia, Plasma 6, SDDM | 26.11 | 25.11 |
| `atlas` | Home server VM: Docker, UniFi OS Server (podman), Tailscale, nightly auto-upgrade | 26.11 | 23.11 |

Both hosts track the release pinned in `flake.nix` (`nixos-26.11`). `stateVersion` is the
release each host was first installed with and should not be bumped on upgrade.

---

## Standalone Home-Manager (non-NixOS)

On any machine with Nix installed:

```sh
git clone <repo> ~/dotfiles
nix run home-manager -- switch --flake ~/dotfiles/nixos#erik@atlas
```

`erik@atlas` is the lightest profile (shell, git, editors, CLI tools) and activates
without touching system configuration.
