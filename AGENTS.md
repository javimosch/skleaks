# AGENTS.md

- `src/rules.src` rules, filtering, self-test · `src/walk.src` roots and path FFI ·
  `src/scan.src` walk and coverage · `src/skill.src` embedded SKILL.md · `src/main.src` CLI.
- Build: `./build.sh`. Test: `timeout 25 machin test src/rules.src test/logic_test.src` and
  `timeout 28 test/e2e.sh` (uses a throwaway HOME).
- Release: bump `version()` in `src/main.src` and the docs, update `CHANGELOG.md`, run
  `scripts/release-build.sh`, test `dist/` binary in clean containers, tag, `gh release create`.
- Invariants: no secret value in any output; an unreadable input means `complete: false`.
- Assemble fake secrets from pieces in sources and tests so they don't match the rules.
- A new high or medium rule needs a unit test.
