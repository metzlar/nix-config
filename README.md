# nix-config

My Nix configs for NixOS and macOS, in one flake.

| Path | Purpose |
| --- | --- |
| `flake.nix` | Inputs and the two systems, `ivan-nix` (NixOS) and `mbp` (macOS) |
| `hosts/ivan-nix/` | NixOS system configuration |
| `hosts/mbp/` | nix-darwin system configuration and Homebrew apps |
| `home/common.nix` | Home Manager settings shared by both machines |
| `home/linux.nix`, `home/darwin.nix` | Home Manager settings for one OS |

Clone this repo and `ai-harness` into `~/Clones/github.com/metzlar/`. Claude Code
and opencode read their instructions from there.

## Apply

```sh
# NixOS
sudo nixos-rebuild switch --flake ~/Clones/github.com/metzlar/nix-config#ivan-nix

# macOS (needs Determinate Nix and Homebrew)
sudo darwin-rebuild switch --flake ~/Clones/github.com/metzlar/nix-config#mbp
```

Nix only sees files that Git tracks, so `git add` new files before applying.

On macOS, Homebrew apps missing from `hosts/mbp/configuration.nix` are
uninstalled along with their data each time the config is applied.

## Update

```sh
nix flake update
```

Versions are pinned in `flake.lock`, so nothing updates until you run this and
apply again.
