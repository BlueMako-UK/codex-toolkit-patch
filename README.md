# Codex Toolkit Patch for OpenCode Desktop

Moves **Codex Usage** to the bottom right of OpenCode Desktop and shows the active OpenAI account’s saved name and remaining quota: `Work · 5h 99% · Week 74%`. Open the popup and click **Enable** next to another account to switch. The active account has a purple **Active** badge. Accounts that need reconnecting have a disabled **Enable** button.

This is an unofficial patch by `jasonstone1999` for [Codex Toolkit](https://github.com/lubshad/opencode-codex-toolkit).

## Install on a Desktop device

Open OpenCode Desktop once to create its profile, then run:

```sh
git clone https://github.com/BlueMako-UK/codex-toolkit-patch.git
cd codex-toolkit-patch
bash install.sh
```

This targets the Rune-based OpenCode Desktop Stable profile on Linux and macOS. For Dev or another profile, set `OPENCODE_DESKTOP_DATA_DIR` to the existing profile directory (the parent of `plugins`). The installer uses Bash, Git, curl, tar, and either `sha256sum` or `shasum`.

Fully quit and reopen Desktop, approve **Codex Usage** if prompted, and open an OpenAI chat.

You can also ask an OpenCode session running **on your Desktop device**:

> Install or update the Codex Toolkit patch by jasonstone1999 from https://github.com/BlueMako-UK/codex-toolkit-patch.

If your chat is connected to a VPS, its terminal commands run there. Use a local session to install the Desktop patch.

## Install on a new VPS

If Desktop connects to a VPS, install the stock Toolkit there with `bash install.sh --server`. This adds the pinned Toolkit release to the VPS’s global OpenCode config. Skip this if that server already has a compatible Toolkit installation. If `opencode` is in a nonstandard location, pass `OPENCODE_BIN=/path/to/opencode`.

The Desktop installer fetches the same pinned upstream package and installs only the patched GUI files. Saved sign-ins remain on the VPS. Switching accounts affects OpenAI chats on that server across devices.

## Update and roll back

On each Desktop device, run `git pull --ff-only` and then `bash install.sh`. The script checks the published archive against the pinned checksum and checks that `footer.patch` applies before replacing anything. An unchanged install is left alone. Replaced copies are saved under `plugin-backups` in the Desktop profile, outside plugin discovery.

To roll back, quit Desktop, move the current `plugins/opencode-codex-toolkit` folder aside, and move the saved copy back there. To return to the stock GUI, move the override out of `plugins`.

For a new Toolkit release, update the version and archive checksum in `install.sh` together. Test the patch against the new package, then verify the footer and popup on the target Desktop version before committing the new pin. Updating OpenCode or the stock Toolkit does not update the local override.
