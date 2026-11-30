# Status

## Branch and checkpoint

- Working branch for the project: `development`.
- `development` contains the Godot 4.7.2 foundation. That work landed in merge commit `28ab7b4e044251dc9018f68cc3d999e13e35830b` of pull request https://github.com/borakutunn/Last-Light/pull/1, which includes `07a91262719a1a0934b00baadf622e11eef2b39e`.
- `main` is still `eab9f065cf80eff0e11971b42161f077a0cf9ccf`, the initial commit. It does not contain the foundation.
- Nothing was force-pushed. `main` was not updated.

## Completed

- Godot 4.7.2 stable, standard non-.NET, is pinned in `tools/godot-pin.env`. Editor version string: `4.7.2.stable.official.ed1daf0bf`.
- Matching export templates are the official `Godot_v4.7.2-stable_export_templates.tpz`. Setup installs `windows_release_x86_64.exe` and `version.txt` (`4.7.2.stable`).
- The project uses the Compatibility renderer and treats untyped GDScript declarations as errors.
- The runnable entry point is the temporary boot fixture at `tests/smoke_fixture.tscn`. It is not gameplay.
- `tools/setup.sh`, `tools/test.sh`, and `tools/build.sh` are the shared commands.
- `.github/workflows/validate.yml` runs those commands and uploads `build/TheLastLight.exe` for 7 days.
- `.cursor/environment.json` runs `bash tools/setup.sh`. If `tools/setup.sh` is missing, that install exits 1. `tools/setup.sh` also exits 1 when the editor archive or the export-template archive required for installation is missing.

## Verification

Reviewed GitHub on 2026-11-30. `git ls-remote` showed `cursor/godot-foundation-5df0` at `ed7458754b8fd453840cbb2326dece260749072d`, matching the local branch before the install fix. A fresh `git clone` of that commit from `https://github.com/borakutunn/Last-Light.git` was tested with empty `XDG_CACHE_HOME` and `XDG_DATA_HOME`, and with `PATH` limited to `/usr/bin:/bin`.

| Check | Result |
| --- | --- |
| Official `SHA512-SUMS.txt` for 4.7.2-stable | Both pinned digests match the editor zip and the export-templates archive. |
| `bash tools/setup.sh` on the fresh clone | Downloaded both archives, SHA-512 matched the pin, installed editor `4.7.2.stable.official.ed1daf0bf` and the Windows x86-64 release template. |
| `bash tools/setup.sh` again | Cache hit after another SHA-512 check. |
| `bash tools/test.sh` | `SMOKE_OK name=The Last Light renderer=gl_compatibility title=The Last Light`, after a headless import and a one-frame headless boot. |
| `bash tools/build.sh` | `TheLastLight.exe`, 109142224 bytes, PE32+ x86-64. |
| GitHub Actions artifact `last-light-windows-x86_64` | Present and not expired on run https://github.com/borakutunn/Last-Light/actions/runs/46485926788 (38935991 archived bytes). |
| Install command with no `tools/setup.sh` | Exit 1: `tools/setup.sh is missing from <directory>. Refusing to continue without the pinned Godot install.` |
| `tools/setup.sh` with no editor archive | Exit 1: `required editor archive is missing: <path>`. |
| Setup, test, and build after re-extracting the verified archives | Passed again. Editor version remained `4.7.2.stable.official.ed1daf0bf`. Export remained 109142224 bytes, PE32+ x86-64. |
| GitHub Actions `Validate` on `07a91262719a1a0934b00baadf622e11eef2b39e` | Passed: https://github.com/borakutunn/Last-Light/actions/runs/46490268606. |

Headless import is not a gameplay test. `development` contains that foundation through the merge above. `main` does not.

## Git identity

Checked in this clone on 2026-11-30. `GIT_AUTHOR_NAME`, `GIT_AUTHOR_EMAIL`, `GIT_COMMITTER_NAME`, and `GIT_COMMITTER_EMAIL` were unset.

- Repository-local `user.name` is `Bora Kutun`. Repository-local `user.email` is `bora.kutun02@gmail.com`. Both are in this clone's `.git/config`. They are not committed, so `development` does not receive that config from this change.
- With those environment variables unset, the author and committer a new commit uses are both `Bora Kutun <bora.kutun02@gmail.com>`.
- The cloud image's global Git config sets `user.name` to `Cursor Agent` and `user.email` to `cursoragent@cursor.com`. Repository-local config takes precedence in this clone.
- A future commit can still record a different identity. `GIT_AUTHOR_NAME`, `GIT_AUTHOR_EMAIL`, `GIT_COMMITTER_NAME`, and `GIT_COMMITTER_EMAIL` override the repository config when they are set. A checkout without this local config, including GitHub Actions and a new clone, uses that environment's identity instead.
- This cloud environment appends `Co-authored-by: Bora <borakutunn@users.noreply.github.com>` to commit messages. That trailer leaves the author and committer unchanged.
- Searches for `mars` and `iaf` found no matches in tracked files or history. Published commits were not rewritten.

## Unresolved

- The saved Cursor environment `4dd21a64-ece6-11f1-a83f-1254d1a6b4db` does not point at `.cursor/environment.json`. A draft build of a non-default commit cannot be promoted, so the saved environment was not changed.
- Cursor builds of the default branch use `main`, which does not contain these files.
- Codex Cloud was not configured or run. The UI steps are in `README.md`.
- The Windows executable was not launched. No Windows machine was available, and Wine was not used.
- The drawn frame and integrated-GPU performance were not verified. An earlier graphical process on this pod reported Mesa llvmpipe, not a hardware GPU, and no frame was captured.

## Decisions

- 4.7.2-stable remains the pin. Godot 4.8 was at rc1 on 2026-11-30 and was not used.
- A missing `tools/setup.sh`, editor archive, or export-template archive is an installation failure. Setup does not continue without the pinned engine.
- The foundation reached `development` through pull request #1. `main` stays unchanged until a milestone is explicitly approved for it.

## Next bounded task

Leave `main` unchanged until a milestone is explicitly approved for it. Gameplay remains out of scope.
