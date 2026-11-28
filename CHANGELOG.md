# Changelog

## v0.2.0 - 2026-11-28
- New medium rules: `cli-secret-flag` (`--apiKey VALUE`), `basic-auth-flag` (`curl -u user:pass`),
  `labelled-code-value` (a value in backticks after a credential label).
- `skill install` and `skill status` report `on_path` and warn when `skleaks` is not on `PATH`.
- Prebuilt static Linux x86_64 binary with checksum; agent onboarding in `llms.txt`.
- Upgrading: `skill install` exits 91 on a v0.1.0 skill file; review it, then use `--force`.

## v0.1.0 - 2026-11-28
- First version.
