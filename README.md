# The Last Light

Godot 4.7.2 stable, standard (non-.NET), Compatibility renderer, typed GDScript. The playable entry point in this revision is a temporary boot fixture. Gameplay is not implemented.

## Prerequisites

Linux x86-64, bash, `curl`, `unzip`, `sha512sum`, and CA certificates. `tools/setup.sh` downloads the pinned official release. A Godot install already on the machine is not used.

The download starts at `https://github.com/godotengine/godot/releases/download/4.7.2-stable/` and redirects to `release-assets.githubusercontent.com`. Both hosts must be reachable.

If `curl`, `unzip`, or `sha512sum` is missing and passwordless `sudo` can run `apt-get`, setup installs `ca-certificates`, `curl`, `unzip`, and `coreutils`. Otherwise setup exits and names the missing command.

Archives go to `$XDG_CACHE_HOME/last-light` (`~/.cache/last-light` when `XDG_CACHE_HOME` is unset). The editor and the Windows export template go to `$XDG_DATA_HOME` (`~/.local/share`). On the machine where setup was measured, the cache was 1.3 GB, the editor 140 MB, and the installed Windows template 105 MB.

## Commands

From the repository root:

```bash
bash tools/setup.sh
bash tools/test.sh
bash tools/build.sh
```

`tools/setup.sh` checks each archive against the SHA-512 digest in `tools/godot-pin.env` before installing it. A cached file that does not match is deleted. A failed download or a mismatched download stops the script. The same command applies the Git identity in `tools/git-identity.env` as repository-local `user.name` and `user.email`, then refuses to continue when a new commit would use a different author or committer.

`tools/test.sh` removes `.godot/`, imports the project headless, runs `tests/smoke.gd`, and boots the main scene for one frame under the headless display server. Headless import is not a gameplay test.

`tools/build.sh` writes `build/TheLastLight.exe`. `build/` and `.godot/` are gitignored.

## Play the export

`build/TheLastLight.exe` is a Windows x86-64 GUI executable. On 64-bit Windows, run that file. Godot does not need to be installed. The window shows the temporary boot fixture: a dark background and the words "The Last Light".

The Validate workflow uploads the same file as the artifact `last-light-windows-x86_64` for pull requests and for pushes to `development`. GitHub keeps the artifact for 7 days. Download it from the workflow run, unzip it, and run `TheLastLight.exe`.

## Branches

`development` is the working branch. `main` is reserved for approved milestones. Integration pull requests target `development`.

## Cursor Cloud

`.cursor/environment.json` is the repository install configuration. The install command enters `/agent/repos/Last-Light` when that checkout exists, then runs `bash tools/setup.sh`. If `tools/setup.sh` is absent, the command prints an error and exits with status 1. It does not continue without Godot.

Cursor uses that file only when the saved environment's environment.json location points at it. The personal environment for this repository, [4dd21a64-ece6-11f1-a83f-1254d1a6b4db](https://cursor.com/dashboard/cloud-agents/environments/e/4dd21a64-ece6-11f1-a83f-1254d1a6b4db), has no repository environment file (`environmentJsonPath` is null). Open that environment and point its environment.json location at `.cursor/environment.json`. The [Cloud Agents settings](https://cursor.com/docs/cloud-agent/settings) page is where an environment shows whether it uses a snapshot or `.cursor/environment.json`, and where Update with Agent, New Setup Run, and Restore from version history are available. This session did not change the saved environment.

[Cloud environment setup](https://cursor.com/docs/cloud-agent/setup) says builds use the default branch. This repository's default branch is `main`. `main` does not contain `.cursor/environment.json` or `tools/setup.sh` until a milestone is merged there. A checkout that has the environment file without `tools/setup.sh` fails installation. The Cloud Agents base-branch setting controls the branch new agent pull requests fork from; leave it blank to keep using the repository default, or set it to `development` when that branch should be the fork point.

This run's pod reported unrestricted egress. That observation is only for this pod.

## Codex Cloud

This session did not open Codex Cloud and did not run a Codex setup. Configure it in the Codex UI. The commands are the same `bash tools/setup.sh` and `bash tools/test.sh`.

Current environments, from [Cloud environments](https://learn.chatgpt.com/docs/environments/cloud-environments):

1. Sign in with the ChatGPT account.
2. In a new task, choose Work in > Cloud, open Select environment, and select Create environment. The same entry is Settings > Codex Cloud > Environments > Create environment.
3. Select `borakutunn/Last-Light`. Connect GitHub if prompted.
4. Select Get started.
5. In the setup conversation, tell Codex to run `bash tools/setup.sh` and then `bash tools/test.sh` from the repository root.
6. Codex records the tested setup in the Install script field. The install script should be `bash tools/setup.sh`. Leave Start skill empty. This project does not start a service.
7. For public internet access, turn on Enable all public internet access, or leave that off and enable package-manager domains. The documented package-manager preset includes `github.com` and `release-assets.githubusercontent.com`. Setup downloads from those hosts. In an Enterprise workspace, Agent Security can still block them; an admin has to allow the hosts if the download fails.
8. No environment variables or HTTP secrets are required.
9. Save, then select Publish. An environment with an Unpublished badge is not available for new tasks. After Environment published appears, start a new task.

Codex documents default disks of 8 GiB for Plus and Edu Plus, and 32 GiB for Pro, Business, Enterprise, Edu, and Edu Pro. The pinned cache is about 1.3 GB, and the installed editor plus Windows template are about 245 MB. Free space inside a Codex VM was not measured here.

Legacy environments used for Code Review and the GitHub and Linear integrations are documented in [Codex Cloud (Legacy)](https://learn.chatgpt.com/docs/environments/cloud-environment). In Codex settings, set the manual setup script to `bash tools/setup.sh`. Those docs say the setup script has internet access and that agent internet access is off by default. This session did not test that split. Later commands locate the editor by its install path, so they do not depend on variables exported by the setup shell.

To change a published environment, open Settings > Codex Cloud > Environments, choose Edit from the environment menu, let Codex test the change, and select Republish.
