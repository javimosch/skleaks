<p align="center"><img src="docs/icon.svg" width="112" alt="skleaks icon: a skill file with one line masked and flagged"></p>

# skleaks

> **Status: v0.2.0, experimental and unaudited.** Findings are pattern matches, not confirmed leaks,
> and no findings does not prove there are no secrets.

Offline scanner for secrets, credentials and tokens in agent skill folders. It reports rule, file
and line, never the secret value, and never edits the scanned folders.

## Install (Linux x86_64)

Static binary from the [latest release](https://github.com/javimosch/skleaks/releases/latest), checked
against its SHA-256 file (this detects a damaged download; it is not a signature).

**Agents:** follow <https://javimosch.github.io/skleaks/llms.txt>. `skleaks skill install` alone is
not enough: the skill needs the `skleaks` command on your `PATH`.

```sh
(
  set -e
  cd "$(mktemp -d)"
  url=https://github.com/javimosch/skleaks/releases/latest/download
  curl -fsSLO "$url/skleaks-linux-x86_64"
  curl -fsSLO "$url/skleaks-linux-x86_64.sha256"
  sha256sum -c skleaks-linux-x86_64.sha256
  mkdir -p ~/.local/bin
  install -m 755 skleaks-linux-x86_64 ~/.local/bin/skleaks
)
command -v skleaks   # must print a path; if not, add ~/.local/bin to PATH
skleaks skill install     # installs the `find-skills-leaks` skill for agents
skleaks scan --format md
skleaks guide             # full manual; `skleaks help-json` lists commands
```

### Build from source

Needs [machin](https://github.com/javimosch/machin) and a C compiler (tested on Linux x86_64 with
machin 0.147.0).

```sh
git clone https://github.com/javimosch/skleaks && cd skleaks && ./build.sh
mkdir -p ~/.local/bin && install -m 755 skleaks ~/.local/bin/
```

Folders scanned by default: `~/.agents/skills`, `~/.claude/skills`, `~/.codex/skills`,
`~/.config/devin/skills`, `~/.config/opencode/skills`, `~/.codeium/windsurf/skills`,
`~/.pi/agent/skills`. Folders and files that resolve to the same place are scanned once.

Exit codes: 0 nothing at or above `--fail-on` (default medium), 92 findings, 93 incomplete scan.
Low severity is counted but hidden unless `--include-low`.

Limits: findings are unverified pattern matches. Only text files up to `--max-bytes` (2 MiB) are
read; `.git`, `node_modules`, `target`, virtualenvs and `__pycache__` are skipped. Encoded or split
secrets are missed. Pattern rules also miss secrets with no recognised label or format, such as
some private keys, passwords in tables and bare random strings. The first scan creates `~/.config/skleaks/key`, used to compute finding IDs.

## License

MIT
