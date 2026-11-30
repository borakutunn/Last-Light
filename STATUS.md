# Status

`development` contains the pinned Godot 4.7.2 foundation, persistent personal Git identity, and Milestone 02. [Identity setup in PR #3](https://github.com/borakutunn/Last-Light/pull/3) · [Playable woodland in PR #4](https://github.com/borakutunn/Last-Light/pull/4)

## Milestone 02

The playable route runs from South Ridge through Watchlight Hamlet to the jetty at Stillwater Pond. It has an original rigged traveler with idle, walk, and sprint loops, camera-relative movement, scenery collision, an elevated camera, and a pause menu. The editable traveler source is in `art-source/traveler.blend`.

Cool fog and amber landmarks guide exploration. Terrain triangles also drive ground collision, and repeated scenery is instanced in spatial batches. Light is presentation at this milestone.

## Verification and setup

- `tools/test.sh` passed clean import, main-scene boot, and gameplay smoke checks for movement, animations, wall collision, camera retraction, jetty access, and pause.
- `tools/build.sh` exported the embedded Windows x86-64 executable. The earlier graphical playthrough used Linux with Mesa llvmpipe. Native Windows launch and integrated-GPU performance remain unverified.
- Setup applies `Bora Kutun <bora.kutun02@gmail.com>` from `tools/git-identity.env` and keeps the platform security hooks. The effective identity and commit-range checks passed. Validate still runs the automated tests and uploads the Windows export.
- The last Cursor check found no repository environment file in the saved configuration. Point it at `.cursor/environment.json` or start from the verified config-change snapshot `bld-20261130-dc4ad974-18b2-4d1f-8e0e-87eb2c41ca6e`. [Cursor environment](https://cursor.com/dashboard/cloud-agents/environments/e/4dd21a64-ece6-11f1-a83f-1254d1a6b4db)

## Next

Playtest the route and camera on target Windows hardware, then choose the next gameplay mechanic.
