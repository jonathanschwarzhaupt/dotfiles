# Dotfiles

This repository contains my personal dotfiles and setup configuration for devcontainers and devpods, managed with [chezmoi](https://chezmoi.io/).

## Overview

This setup is designed to quickly configure a consistent development environment across different containers and pods using a `postCreateCommand` in `devcontainer.json`.

## Structure

- **`dot_config/`** - Configuration files managed by chezmoi (the `dot_` prefix represents the actual `.config/` directory)
  - `mise/` - Tool version management configuration
  - `nvim/` - Neovim configuration with AstroNvim setup
- **Setup script** - Automated installation and configuration script executed as postCreateCommand

## Tools & Configuration

**Development Tools** (managed via mise):
- Core utilities: `bat`, `fzf`, `lsd`, `ripgrep`
- Git tooling: `lazygit`
- Editor: `neovim` with custom AstroNvim configuration
- Dotfiles management: `chezmoi`

**Neovim Setup**:
- AstroNvim-based configuration
- Tokyo Night Storm colorscheme
- Language support for JSON, TOML, YAML, and Markdown
- Custom plugins and disabled components for a streamlined experience

## Chezmoi

Chezmoi manages the dotfiles by:
- Tracking configuration files in this repository
- Applying them to the correct locations (`dot_config` → `~/.config`)
- Enabling version control and templating of dotfiles
- Providing consistent deployment across different environments

## Daily operations

### 1. Add new files or folders

```bash
chezmoi add ~/.config/foo/config.toml   # a single file
chezmoi add ~/.config/foo               # a folder, recursively
```

### 2. Update files that are already tracked

Edited the real file (e.g. `~/.bashrc`)? Copy the change back into the repo:

```bash
chezmoi re-add ~/.bashrc   # one file (omit the path to re-add all changed files)
```

`re-add` skips templates (`*.tmpl`). Edit those in the repo instead: `chezmoi edit --apply <target>`.

### Commit and push (after 1 or 2)

```bash
chezmoi diff                     # check what differs between the repo and the home directory
chezmoi git -- add -A
chezmoi git -- commit -m "..."
chezmoi git -- push
```

### 3. Pull and apply on another machine

```bash
chezmoi git -- pull --rebase   # fetch changes
chezmoi diff                   # preview what would change
chezmoi apply                  # write the changes to the home directory
```

`chezmoi update` does the pull and apply in one step, without the preview.

### 4. Update tools and Neovim plugins

```bash
mise outdated                              # show stale tool installs
mise up                                    # upgrade all tools to the newest version their pin allows
nvim --headless "+Lazy! update" +qa        # update Neovim plugins (incl. AstroNvim patch/minor releases)
chezmoi re-add ~/.config/nvim/lazy-lock.json   # sync the updated plugin lockfile back into the repo
```

For a new AstroNvim **major** version (e.g. v7 → v8): check the migration guide at
<https://docs.astronvim.com/configuration/v7_migration/> (adjust version in URL), bump the pin
`version = "^7"` in `dot_config/nvim/lua/lazy_setup.lua`, then `chezmoi apply` and run the
plugin update above. Commit and push as usual afterwards.

## Templates and secrets

Files ending in `.tmpl` are [Go templates](https://www.chezmoi.io/user-guide/templating/) that chezmoi renders on `chezmoi apply`. Secrets are never stored in this public repo: a template only contains a 1Password reference such as `{{ onepasswordRead "op://<vault>/<item>/<field>" }}`, and chezmoi fetches the value at apply time. A `private_` prefix gives the resulting file mode `0600`. This needs the [1Password CLI](https://developer.1password.com/docs/cli/) (`op`), signed in on that machine (`op account list` shows your account); otherwise `chezmoi apply` fails on these templates.
