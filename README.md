# cc

Claude Code skills and CLAUDE.md templates for software development workflows.

## Setup

Bootstrap Claude Code, configure PATH, and create a default `~/.claude/CLAUDE.md`:

```sh
curl -fsSL https://raw.githubusercontent.com/wazzzy/cc/main/setup.sh | bash
```

## Statusline

A highly customizable status line formatter for Claude Code CLI. `setup.sh` installs and
configures it, so the curl one-liner above carries your statusline to any machine:

1. `npm install -g ccstatusline`
2. downloads `src/statusline/settings.json` → `~/.config/ccstatusline/settings.json`
3. merges the `statusLine` key into `~/.claude/settings.json` (other keys preserved)

These three steps are non-fatal — a box without `npm` or `python3` still completes the rest
of the setup, with a warning.

### Changing the preferences

`src/statusline/settings.json` is the single source of truth. Edit it directly, or regenerate
it from a machine you have configured the way you like:

```sh
# tweak interactively, then copy the result back into the repo
ccstatusline
cp ~/.config/ccstatusline/settings.json src/statusline/settings.json
```

Commit and push — `setup.sh` fetches from `main`, so the next machine picks it up.

To run the configuration TUI without installing it globally:

```sh
npx -y ccstatusline@latest
bunx -y ccstatusline@latest   # or with Bun (faster)
```

## Usage

### skills

#### Install

Bare install copies user-scoped skills to `~/.claude/skills/`:

```sh
uvx --from git+https://github.com/wazzzy/cc skills install
```

Install a project-scoped skill to `.claude/skills/` in cwd:

```sh
uvx --from git+https://github.com/wazzzy/cc skills install tdd-backend
```

Install into [pi](https://github.com/mariozechner/pi) instead of Claude Code (user-scoped → `~/.pi/agent/skills/`, project-scoped → `.pi/skills/`):

```sh
uvx --from git+https://github.com/wazzzy/cc skills install --pi
uvx --from git+https://github.com/wazzzy/cc skills install tdd-backend --pi
```

#### List

```sh
uvx --from git+https://github.com/wazzzy/cc skills list
```

```
  interrogate        (user)
  issues-from-prd    (user)
  mr-review          (user)
  plan-from-prd      (user)
  tdd-backend        (project)
  tdd-frontend       (project)
  write-prd          (user)
```

#### Uninstall

```sh
uvx --from git+https://github.com/wazzzy/cc skills uninstall
```

Named uninstall routes by scope:

```sh
uvx --from git+https://github.com/wazzzy/cc skills uninstall tdd-backend
```

Uninstall from pi directories:

```sh
uvx --from git+https://github.com/wazzzy/cc skills uninstall --pi
uvx --from git+https://github.com/wazzzy/cc skills uninstall tdd-backend --pi
```

### templates

#### List

```sh
uvx --from git+https://github.com/wazzzy/cc templates list
```

```
  django    (default: ./backend/)
```

#### Init

Copy the Django CLAUDE.md into `./backend/`:

```sh
uvx --from git+https://github.com/wazzzy/cc templates django
```

Custom target path:

```sh
uvx --from git+https://github.com/wazzzy/cc templates django --path ./my-app
```

Overwrite existing:

```sh
uvx --from git+https://github.com/wazzzy/cc templates django --force
```

## Skills

| Skill | Scope | Description |
|---|---|---|
| `interrogate` | user | Stress-test a plan through relentless interviewing |
| `write-prd` | user | Create a PRD through user interview and codebase exploration |
| `plan-from-prd` | user | Turn a PRD into a multi-phase implementation plan |
| `issues-from-prd` | user | Break a PRD into independently-grabbable issues |
| `mr-review` | user | Review a GitLab merge request via `glab` (see [INSTALL-GLAB.md](src/skills/mr-review/INSTALL-GLAB.md) for `glab` setup) |
| `tdd-backend` | project | TDD for Python/Django with red-green-refactor |
| `tdd-frontend` | project | TDD for TypeScript/React/Next.js with RTL + Vitest |

## Templates

| Template | Default path | Description |
|---|---|---|
| `django` | `./backend/` | CLAUDE.md for Python/Django projects |

## Run claude without flicker

```
CLAUDE_CODE_NO_FLICKER=1 claude
```
