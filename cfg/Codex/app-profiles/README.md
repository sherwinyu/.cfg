# Personal and work ChatGPT instances

Use the ordinary `/Applications/ChatGPT.app` for the existing personal profile.
Open `~/Applications/ChatGPT GAMMA.app` for the separate work profile. The GAMMA
launcher has a blue icon and a distinct Finder/Spotlight name. Both profiles
can run together.

Hammerspoon's **Zoot + comma** toggles only the personal instance; **Zoot + /**
opens the GAMMA work launcher. The personal shortcut checks each main process's
launch arguments instead of selecting the first shared bundle ID. It recognizes
the ordinary app launch and an explicit personal `--user-data-dir`; if process
inspection fails or arguments are unfamiliar, it alerts rather than guessing.
When personal is closed, it launches the signed app with `CODEX_HOME=~/.codex`
and both Electron data overrides set to `~/Library/Application Support/Codex`.

## Install or refresh the launcher

```sh
python3 ~/cfg/Codex/app-profiles/install.py
```

The launcher runs the official, signed `/Applications/ChatGPT.app` with:

- `CODEX_HOME=~/Library/Application Support/ChatGPT Profiles/Work/codex`
- `CODEX_ELECTRON_USER_DATA_PATH=~/Library/Application Support/ChatGPT Profiles/Work/app`
- `--user-data-dir` pointing to the same work app directory

The first path holds Codex credentials, settings, and local conversations. The
second holds Electron state and browser sessions. Directories are private to
this macOS user. Personal credentials and conversations are not copied.

The explicit Electron data path enables a per-profile instance lock: reopening
the launcher returns to the existing work instance. These internal options were
verified in ChatGPT 26.1027.30824 (22943), which uses the same three overrides
for its demo instance. Future updates may require rechecking the options.

The running Dock tile and menus still use **ChatGPT**. The blue GAMMA name/icon
belongs to the launcher; use that launcher whenever reopening the work profile.
The earlier `ChatGPT Work.app` launcher is an equivalent alias to this profile.
Different in-app themes can help distinguish personal and work windows.

## Why the custom application copy was retired

A locally re-signed copy gave the running app its own Dock identity, but its
Computer Use helper rejected it during permission setup with:

`Codex Computer Use Apple Event error -10000: Sender process is not authenticated`

The app also logged `dynamic_app_tools_peer_rejected` with
`reason=missing-code-signing-identity`. These are signing/authentication problems,
not evidence that an Accessibility toggle should be reset. The custom copy was
archived under the work profile's `app-backups` with an `.app.backup` suffix;
the custom builder was removed. Do not bypass helper authentication checks.

The current launcher uses the unmodified vendor app, retains the existing work
login/data, and follows the vendor app's normal update path. There is no custom
library-validation exception on the running work app. Both running instances
still share macOS file access and may discover global skills; separate profiles
are not separate OS users or security sandboxes.

For genuine OS permission prompts, review **Codex Computer Use** in System
Settings > Privacy & Security > Accessibility and Screen & System Audio
Recording. User consent is still required. Do not reset the personal app's
permissions while diagnosing work-profile issues.

Move the GAMMA launcher to Trash to remove it. Work profile data remains in the
locations above for later reuse.

## Icon source

`gamma-icon.png` was made with the built-in image generation tool from the
installed `icon-chatgpt.png`. `gamma-icon.icns` packages resized versions for
macOS. The generation prompt was:

> Edit target: the supplied ChatGPT macOS application icon. Produce a blue
> variant for a personal work-account app called ChatGPT GAMMA. Preserve exactly
> the existing six-loop ChatGPT knot geometry, rounded-square tile silhouette,
> centered composition, bevels, and surrounding transparent margin. Recolor
> only: the tile becomes a rich luminous cobalt/azure blue with a restrained
> smooth gradient, and the knot becomes pale icy blue-white for strong contrast.
> Polished native macOS app icon, no text, no extra symbols or objects. Square
> image, transparent outside the rounded-square tile.
