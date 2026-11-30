# The Last Light

Explore a woodland after the sun disappears. Milestone 02 starts on South Ridge and follows a trail through Watchlight Hamlet to Stillwater Pond.

## Play

Download the `last-light-windows-x86_64` artifact from a successful **Validate** workflow run. Extract the ZIP and open `TheLastLight.exe` on 64-bit Windows. The executable includes the game data and runs without the Godot editor. A local export is available at `build/TheLastLight.exe`.

| Input | Action |
| --- | --- |
| W, A, S, D | Move relative to the camera |
| Mouse | Orbit the camera |
| Left or right Shift | Sprint while moving |
| Esc | Pause or resume |

The pause menu releases the pointer and offers **Resume** and **Quit to desktop**.

## Develop

Use Linux x86-64 with Bash, Git, Python 3, `curl`, `unzip`, `sha512sum`, and CA certificates. The pinned toolchain is Godot 4.7.2 stable, standard non-.NET, with the Compatibility renderer. Run these from the repository root.

```bash
bash tools/setup.sh
bash tools/test.sh
bash tools/build.sh
```

Setup downloads the official engine and matching templates from GitHub and checks both against `tools/godot-pin.env`. Allow `github.com` and `release-assets.githubusercontent.com`. Downloads go into the XDG cache, and the editor and Windows template go into the XDG data directory. Budget about 1.6 GB for the toolchain.

Setup also applies the personal Git author and committer from `tools/git-identity.env` to the repository-local configuration. Run `bash tools/check-git-identity.sh` before committing or pushing. The check rejects a mismatched local or effective identity. Validate checks recorded author and committer identities on pull-request commits and on non-merge commits pushed to `development`.

The test script performs a clean import, exercises the playable scene through the headless smoke test, and boots the main scene. For a graphical run, open `project.godot` in the pinned editor and run the project, or launch it from the checkout.

```bash
"${XDG_DATA_HOME:-$HOME/.local/share}/last-light/godot/4.7.2-stable/Godot_v4.7.2-stable_linux.x86_64" --path .
```

The build script exports an embedded Windows x86-64 executable. GitHub Actions runs validation and export for pull requests and for pushes to `development`, then retains the Windows artifact for seven days.

## Art and audio

The environment meshes, shaders, traveler, and wind loop are original to The Last Light. The editable traveler rig, skinned mesh, and locomotion actions are in `art-source/traveler.blend`. Export the full scene as glTF Binary with skinning, Y-up, and animation actions enabled to `assets/character/traveler.glb`. Godot imports actions ending in `-loop` as looping clips. The Blender source is excluded from Godot imports. The terrain, props, and vegetation are authored in `game/world/` and need no external asset tools at runtime.

## Branches and cloud

Cursor and Codex take turns on `development`. Start from the latest `origin/development`, validate, and push there directly when supported. Use a temporary branch when the platform requires one or for a risky experiment. Changes to `main` require approval.

- In Cursor Cloud, set the saved environment's repository configuration to `.cursor/environment.json` and choose a checkout that contains `tools/setup.sh`. The config runs the same pinned setup and applies the personal Git identity.
- In Codex Cloud, choose `borakutunn/Last-Light` with a `development` checkout and use `bash tools/setup.sh` as the install script. Allow the release download hosts above. The project has no service startup, external credentials, or required environment variables.
