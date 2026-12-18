---
name: setting-up-a-project
description: Adds the repository files for agent work with Superpowers, worktrees and shared agent instructions. Use only when the user runs /skill:setting-up-a-project in the root of a git repository.
disable-model-invocation: true
---

# Set up a project for agent work

The user's dotfiles supply the global setup: the operating rules, Pi packages, worktrunk and Rex. This skill adds the files that each repository needs.

## Rules

- Write no file before the user approves the diff.
- Do not commit. The user commits.
- Keep existing content. Add to a file. Do not replace it.
- Ask one question at a time. Give your recommendation with each question.
- Never read the content of `.env` files or other files that can contain secrets. Check only that they exist.

## 1. Read the repository

Find these items. Do not ask the user for facts that the repository shows.

- The languages and package managers: `pyproject.toml`, `uv.lock`, `package.json`, `go.mod`, `Cargo.toml`, `mise.toml`.
- The commands that format, lint and test the code.
- The files `AGENTS.md`, `CLAUDE.md`, `.pi/settings.json`, `.config/wt.toml` and `.gitignore`.
- Gitignored files that a new worktree needs, for example `.env` files. Use `ls` or `git check-ignore` to find them. Do not open them.
- Skills in `.agents/skills/` or `.pi/skills/` that design or plan changes.

## 2. Ask the user

1. What is the project for, in one or two sentences? Ask only if `AGENTS.md` and `README.md` do not say it.
2. Where do Superpowers specs and plans go? Recommend `.scratch/<slug>/`. Git ignores that folder, so the documents stay local. The alternative is the Superpowers default, `docs/superpowers/`, which the repository keeps.
3. Which commands prepare a new worktree? Propose them from step 1.

## 3. Prepare the files

**`.pi/settings.json`.** Read the Superpowers source in `~/.pi/agent/settings.json`, for example `git:github.com/obra/superpowers@v7.1.0`. Add the same source to `packages`. Keep all other keys.

**`AGENTS.md`.** If the file does not exist, write the purpose and the commands. Then add this section:

```markdown
## Superpowers

- Specs and plans go to `<location>`. <For .scratch/: They stay local. Durable knowledge goes to docs/ or this file.>
- Worktrees: `wt switch --create` runs the setup in `.config/wt.toml`. Without worktrunk, use `.worktrees/<branch>` and run the same setup.
```

If step 1 found a skill that designs or plans changes, add one line: "`<skill>` is the design step. Do not run `brainstorming` in addition."

Do not copy rules from `~/.pi/agent/AGENTS.md`. Write only rules for this repository.

**`CLAUDE.md`.** If the file does not exist, write one line: `@AGENTS.md`. If it exists without that import, ask the user.

**`.config/wt.toml`.** Use this form. Replace the file list and the command with the results of step 2.

```toml
# worktrunk (wt): setup for a new worktree. Project hooks ask for approval once per command.

# Before the worktree is handed over: env files from the main checkout, as links.
[pre-start]
env = "for f in .env; do if [ -e {{ primary_worktree_path }}/$f ]; then ln -sfn {{ primary_worktree_path }}/$f $f; fi; done"

# In the background: install the dependencies.
[post-start]
deps = "uv sync --quiet"
```

Do not use `wt step copy-ignored` if gitignored files contain data or secrets. It copies all gitignored files.

**`.gitignore`.** Add each line that is missing: `.worktrees/`, `.pi/git/`, `.pi/npm/`. Add `.scratch/` if the user chose it.

## 4. Show, write and check

1. Show each new or changed file as a diff.
2. Write the files after the user approves them.
3. Run `wt hook show`. Make sure that it reads `.config/wt.toml` without errors.
4. Tell the user the next steps:
   - Commit the files.
   - Start `pi` again in this directory and trust the project. Pi then installs Superpowers.
   - Make worktrees with `Ctrl+Space g` in Rex, or with `wt switch --create <branch>`.
