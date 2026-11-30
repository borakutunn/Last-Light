# Development rules

- `development` is the canonical branch. Cursor and Codex work sequentially. Fetch `origin`, start at the latest `origin/development`, and read `GAME_DESIGN.md` and `STATUS.md`.
- Keep changes within the requested scope. Use the pinned Godot Compatibility renderer, typed GDScript, and built-in Godot systems. Use original or suitably licensed assets and record third-party licenses. Keep credentials out of Git.
- Use the shared `tools/setup.sh`, `tools/test.sh`, and `tools/build.sh` scripts in either environment. Keep the automated smoke test and Windows x86-64 export working. Report what was verified and any blockers.
- Update `STATUS.md` briefly, then commit and push to `development` when supported. Use temporary branches only when required by the platform or for risky experiments. Never force-push or rewrite published history. Modifying `main` requires explicit approval.
- Use `Bora Kutun <bora.kutun02@gmail.com>` as both author and committer. Setup configures this identity from `tools/git-identity.env`. Run `bash tools/check-git-identity.sh` before each commit and push, and stop if it fails. Preserve platform security hooks and their configuration. Leave hook-generated trailers as installed.
