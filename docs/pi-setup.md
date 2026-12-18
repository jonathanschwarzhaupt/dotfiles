# Pi setup

How my coding-agent setup is built, where it lives, and how to change or undo it.
Last reviewed: 2026-12-18 (Pi 1.10.0, Superpowers v7.1.0).

## What is installed and why

| Piece | Why |
|---|---|
| Global constitution (`AGENTS.md`) | My operating rules for every agent: adapted Clanker Constitution (Kenn, CC BY 4.0) plus my stack, git and data rules. ~70 lines, written for agents. |
| Same file for Claude Code | Symlink `~/.claude/rules/constitution.md`. One source; `~/.claude/CLAUDE.md` stays separate. |
| Superpowers (obra/superpowers v7.1.0) | Execution discipline: TDD, debugging, verification, worktrees, subagent-driven development. Global entry is **installed but off**; repos switch it on. |
| Global Pi packages | `pi-claude-subscription` (main provider), `rpiv-ask-user-question`, `rpiv-web-tools`, `pi-paster`. |
| Subagent extension + agents/prompts | Pi's example subagent workflow; Superpowers uses its `subagent` tool. |

The global layer stays small. Heavier things load per project.

## Where each file lives

| Target | chezmoi source | Notes |
|---|---|---|
| `~/.pi/agent/AGENTS.md` | `dot_pi/agent/AGENTS.md` | The constitution. |
| `~/.claude/rules/constitution.md` | `dot_claude/rules/symlink_constitution.md` | → `../../.pi/agent/AGENTS.md` |
| `~/.pi/agent/settings.json` (0600) | `dot_pi/agent/modify_private_settings.json` | modify-template: owns only `theme`, `packages`, `extensions`. Pi keeps writing its own keys. Keys come out sorted. |
| `~/.agents/skills/` | `dot_agents/skills/` | Canonical skill folder (Pi, Codex, ...). |
| `~/.claude/skills/<name>` | `dot_claude/skills/symlink_<name>` | One symlink per shared skill; the folder also holds unmanaged work skills. |
| Never in chezmoi | `.chezmoiignore` | `auth.json`, `mcp-auth.json`, `models-store.json`, `sessions/`, `trust.json`, `npm/`, `git/`, `tmp/` |

Not managed on purpose: `~/.pi/agent/extensions/herdr-agent-state.ts` (until Rex replaces Herdr),
`~/Projects/pulse-technologies-gmbh/AGENTS.md` (work context, loaded for every repo below it).

Omarchy adds its own pieces (not mine, not in chezmoi): `~/.pi/agent/extensions/omarchy` and
`~/.pi/agent/skills/omarchy-*`. Its `web_search`/`web_fetch` are disabled in the settings template
because they collide with `rpiv-web-tools`, which also works on non-Omarchy machines.

## Rex, rex-rune and worktrees (test drive since 2026-12-18)

| Piece | Where | Notes |
|---|---|---|
| Rex server 1.0.1 | pacman `[rex]` (`/etc/pacman.d/rex.conf`) | Personal server: `rex server install` = user socket + lingering. Restores Pi sessions after a restart (built-in rule). |
| rex-rune 0.23.0 (unofficial Linux client) | pacman `[rex-linux]` (`/etc/pacman.d/rex-linux.conf`), key `4BC4B85F4AF37FA0D834B0B52B192F3817340BAB` locally signed | Updates via `omarchy update`; its in-app updater asks for the admin password each time. Replace with the official client when Superlogical ships one. |
| worktrunk (`wt`) | Arch `extra` | Creates worktrees next to the repo: `../<repo>.<branch>`. |
| rex-worktrunk plugin | `.chezmoiexternals/rex-worktrunk.toml`, pinned commit | `Ctrl+Space g` switch/create, `Ctrl+Space d` remove. Needs **Remote control** and **Allow script prompts** for the host in rex-rune. |
| `~/.config/rex/init.lua` | `dot_config/rex/init.lua` | Loads the plugin and its keys. |

Repo setup on create: `.config/wt.toml` (medipulse-transaction-classifier, PR #165) links `.env*` from the main checkout
and runs `uv sync` in the background. `wt step copy-ignored` is avoided on purpose: it would copy banking data.
The Rex skill stub (`~/.agents/skills/rex`, linked into `~/.claude/skills`) only deploys where `rex` is installed.

Flow: Rex/worktrunk creates the worktree and its session, start `pi` inside; Superpowers sees the
linked worktree and does not create another. A new worktree installs the project's Pi packages on first start.

`/etc` is not in chezmoi. `omarchy refresh pacman` and `omarchy channel set` overwrite `/etc/pacman.conf`
and drop both Include lines; the packages then stop updating without notice. Fix:

    echo 'Include = /etc/pacman.d/rex.conf' | sudo tee -a /etc/pacman.conf
    echo 'Include = /etc/pacman.d/rex-linux.conf' | sudo tee -a /etc/pacman.conf

Undo: `sudo pacman -Rns rex-rune-bin worktrunk`, remove `/etc/pacman.d/rex-linux.conf` and its Include line,
`sudo pacman-key --delete 4BC4B85F4AF37FA0D834B0B52B192F3817340BAB`, `rex server uninstall`,
delete `dot_config/rex/` and `.chezmoiexternals/rex-worktrunk.toml`.

## New machine

1. Unlock 1Password (`op signin`), then `chezmoi init --apply` (or `chezmoi update`). mise installs the tools, wt included.
2. Pi: Omarchy ships it (pacman). macOS: `curl -fsSL https://pi.dev/install.sh | sh`. NixOS: Pi's flake.
3. `claude`, then `/login`. pi-claude-subscription uses Claude Code's login.
4. Gemini: `pi`, then `/login`, or put the `!op read ...` line into `~/.pi/agent/auth.json` (not in chezmoi).
5. Rex: check `rex version` in a terminal, then `chezmoi apply` again so the Rex skill deploys.
   In the client: Remote control and Allow script prompts for the local host.
6. New project: `cd` into it, `pi`, `/skill:setting-up-a-project`. The skill writes `.pi/settings.json`,
   the Superpowers section in `AGENTS.md`, `CLAUDE.md`, `.config/wt.toml` and `.gitignore` lines, after you approve the diff.
   macOS note: `~/.zprofile` gets mise's shims (modify script), because Rex plugins run `wt` in a login zsh.

## How Superpowers behaves with my rules

- Small, clear change: no brainstorming, spec or plan. TDD, verification and a feature branch
  (own worktree when started from the main checkout) still apply.
- Design work in medipulse-transaction-classifier: the repo's `planning-a-change` replaces `brainstorming`;
  then `writing-plans` per PR slice. Specs and plans stay in gitignored `.scratch/<slug>/`.
- Worktrees: the session layer (Rex, T3) creates them; the skill only sets them up. Fallback: `.worktrees/`.

## Turn Superpowers on for another project

Personal repo (uses my global pinned copy, nothing committed):

    cd <repo> && pi config --local      # toggle the Superpowers skills + extension on
    echo .pi/settings.json >> .git/info/exclude

Team repo (self-contained, works for anyone on Pi):

    cd <repo> && pi install -l git:github.com/obra/superpowers@v7.1.0
    # commit .pi/settings.json; add a thin adapter section to the repo AGENTS.md if the repo has its own planning skill
    # Claude Code users: /plugin install superpowers@claude-plugins-official, and CLAUDE.md = "@AGENTS.md"

Check: `pi -p --mode json "..."` and look for `SKILL.md` reads in the tool calls.

## Update Superpowers

Read the release notes and the diff of `.pi/extensions/` and `skills/using-superpowers/` first.
Then bump the tag in `modify_private_settings.json` and in each repo's `.pi/settings.json`.

## Undo everything

1. Global constitution: `git -C ~/.local/share/chezmoi log -- dot_pi/agent/AGENTS.md`, restore the old version, `chezmoi apply ~/.pi/agent/AGENTS.md`.
2. Claude Code link: delete `dot_claude/rules/`, then `rm ~/.claude/rules/constitution.md`.
3. Superpowers globally: remove its entry from `modify_private_settings.json`, `chezmoi apply ~/.pi/agent/settings.json`, `rm -rf ~/.pi/agent/git/github.com/obra/superpowers`.
4. Superpowers in a repo: `pi remove -l git:github.com/obra/superpowers` (or delete `.pi/`), drop the adapter section from `AGENTS.md`.
5. Settings template back to a plain file: delete `modify_private_settings.json` and `chezmoi add ~/.pi/agent/settings.json`.

## Gotchas

- `chezmoi diff`/`status` stop at the first template that calls `onepasswordRead` while 1Password is locked. Unlock `op` or diff explicit targets.
- `chezmoi apply <file>` does not create a missing parent directory; include the directory.
- Omarchy updates can change Pi (it moved Pi from mise to the `pi-coding-agent` package) and link new extensions. If Pi refuses to start with "Tool ... conflicts", check `~/.pi/agent/extensions/`.
- Context files load without project trust; project packages (`.pi/settings.json`) only after trust.

## Open decisions

- `pi-claude-subscription` is my main provider, kept on purpose. It contradicts my earlier rule not to wire
  a Claude consumer subscription into Pi through a third-party extension; revisit if Anthropic's terms or the extension change.
- Medipulse repo: the setup changes are written but not committed. The "Agent skills" (Pocock) section is marked Claude-only; decide whether Superpowers replaces Pocock in Claude Code.
- Worktree setup: `.env` links are documented but not automated (the `--version` run did not need them).
- `quietStartup`, `collapseChangelog` came from Omarchy and are not owned by the template.
- Second opinion from another model family (Wes's step 2): use Gemini via Pi.
- Verify Claude Code loads `~/.claude/rules/constitution.md` (run `/memory` in Claude Code).

## Next candidates (not set up yet)

- **roborev**: continuous local review of every commit; would sit at the same git-hook layer as the docs gate.
- **agentsview**: session and token analytics across harnesses.
- **kata**: agent-native issue tracker; compare with Linear-for-humans before adopting.
- **`rex skill setup`**: Rex's own skill and hooks so agents know their Rex session; check what it installs first.
