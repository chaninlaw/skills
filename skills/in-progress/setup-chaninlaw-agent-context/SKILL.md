---
name: setup-chaninlaw-agent-context
description: "Set up personal agent instructions on a machine: AGENTS.md for home and your projects folder, a THINKING.md that learns how you decide, and the links that make Claude Code and Antigravity load all three."
disable-model-invocation: true
---

# Setup agent context

Three files, each with one real copy, loaded by every supported agent:

| File | Holds |
|---|---|
| `~/AGENTS.md` | How to talk to the user, delegate, and advise them |
| `<projects>/AGENTS.md` | How to work on code under the projects folder |
| `~/THINKING.md` | The user's decision principles, updated by agents as they learn |

The setup is **idempotent**: re-running fills gaps and changes nothing else. `~/THINKING.md` is learned data, so an existing one is always kept as it is.

## 1. Explore

Read before asking.

- List the Claude config dirs: `~/.claude*` folders holding a `settings.json`. The current one is `$CLAUDE_CONFIG_DIR`, else `~/.claude`. Note which `CLAUDE.md` files are symlinks to another config, since an edit reaches all of them.
- List the candidate projects folders that exist: `~/dev`, `~/code`, `~/projects`, `~/src`.
- For each candidate, run `scripts/link.sh --dry-run <projects> <claude-config-dir...>`. It reports what is linked, missing or in conflict; `missing` lines and a non-zero exit are normal before the files are written.
- Read any existing `AGENTS.md` and `CLAUDE.md` in the home folder and each candidate, following symlinks.
- Find name candidates: `git config --global user.name`, and the account's full name (`id -F` on macOS, `getent passwd "$USER"` on Linux).
- Check whether the home folder or a candidate is itself a git repository with a remote. If so, tell the user these files could be published with it.

## 2. Ask

Ask with the AskUserQuestion tool; where the agent has no such tool, ask in chat. The tool takes up to four questions per call with two to four options each, so split them over two calls. Put the detected or recommended answer first. Skip whatever existing files already answer.

1. **Name**: what agents should call the user. Offer the candidates found; never settle on one without an answer.
2. **Reply language**: the language of this conversation first, then English, or another common language when the conversation is already in English.
3. **Tone**: warm colleague, concise and direct, or patient teacher.
4. **Projects folder**: the candidates found in step 1, else `~/dev` or `~/code`. Create the chosen folder if it does not exist.
5. **Work done there**: React with shadcn/ui and Tailwind, or other. React adds the frontend section; other leaves it out with no further questions.
6. **Claude config dirs**: only when there is more than one. Name the current one when running in Claude Code, and say that every chosen config shares the same principles.

## 3. Draft and confirm

Fill the templates, replacing every `{{slot}}`:

- `~/AGENTS.md` from [home-template.md](references/home-template.md). When the reply language is Thai, append the bullets in [language-thai.md](references/language-thai.md) to its Communication section.
- `<projects>/AGENTS.md` from [projects-template.md](references/projects-template.md). When the user chose React, append [frontend-react.md](references/frontend-react.md).
- `~/THINKING.md` from [thinking-template.md](references/thinking-template.md), only when it does not exist.

When a file already exists, keep the user's text and add only the sections it lacks. When `CLAUDE.md` in the home or projects folder is a real file, append its content to `AGENTS.md` after the template's sections, one heading level down where needed, then rename the original to `CLAUDE.md.bak` (or the next free name if that exists) so the link can take its place. A config dir's `CLAUDE.md` stays a real file.

Show new files in full and changed files as a diff. Write after the user approves.

## 4. Link

Run `scripts/link.sh <projects> [claude-config-dir...]`, passing the chosen config dirs. It creates:

- `CLAUDE.md -> AGENTS.md` in the home and projects folders, for Claude Code.
- An `@~/THINKING.md` line in each config dir's `CLAUDE.md`, added after the existing text.
- `~/.gemini/AGENTS.md -> ~/AGENTS.md` and the `agent-context` plugin in `~/.gemini/config/plugins/`, when `~/.gemini` exists.

The script leaves conflicting files untouched and exits non-zero. Show the conflict to the user, resolve it with them, and run it again.

Why the import sits in the config dir: Claude Code asks for approval in every project before a `CLAUDE.md` outside it, such as `~/CLAUDE.md`, may import an external file. The config dir's own `CLAUDE.md` needs no such approval, so new repositories load the principles too.

Why a plugin: Antigravity stops looking for `AGENTS.md` at the repository root, so it never reaches the projects folder, and it does not expand Claude's `@path` imports. Plugin rules load everywhere, which is why the projects file opens by stating its scope. They also need `trigger: always_on` frontmatter, which the generated wrappers carry so the real files stay clean.

## 5. Verify

Run `scripts/verify.sh <projects> [claude-config-dir...]` with the same config dirs. It starts each installed agent once, without tools, in a temporary repository under the projects folder, and checks that the title of all three files is in context. This uses a little of the user's quota.

Done when every installed agent reports `ok` for all three files. An agent that is not signed in shows its error under `MISSING`: report it as unverified and give the user the command to re-run after signing in. Report the files written and any agent that was skipped. New principles take effect from the next session.
