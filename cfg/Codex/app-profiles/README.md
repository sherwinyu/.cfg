# Personal and work ChatGPT instances

The ordinary `/Applications/ChatGPT.app` remains the personal instance, with
its existing login and data. Open `~/Applications/ChatGPT GAMMA.app` for the
work instance with a distinct Dock name and blue icon. Both can run together.
GAMMA reuses the work profile created by the original launcher.

## Customized GAMMA app

The custom copy has its own bundle identifier, localized name, and ICNS icon.
A small native executable supplies the work-profile startup arguments even
when opened directly from Finder, Spotlight, or the Dock. The copied Electron
executable and the outer launcher are locally signed. The original vendor app
and the copied vendor frameworks/helpers are not re-signed or modified.

After updating the ordinary ChatGPT app, quit GAMMA and refresh it with:

```sh
python3 ~/cfg/Codex/app-profiles/install-gamma.py --allow-library-validation-exception
```

This requires the Xcode Command Line Tools. The installer verifies signatures,
retains the previous copy under the work profile's `app-backups`, and preserves
work login/data. In-app updating is disabled with `CODEX_SPARKLE_ENABLED=false`
to keep an update from replacing the customized identity and startup settings.

Tradeoffs accepted on 2026-11-03:

- The locally signed Electron executable has
  `com.apple.security.cs.disable-library-validation=true` so it can load the
  original OpenAI-signed framework. Hardened Runtime remains enabled. This is
  a per-executable exception, not a system-wide change.
- The local copy cannot claim OpenAI's team ID, shared Keychain groups,
  associated domains, push-notification entitlement, or provisioned app groups.
  Signing-dependent integrations may not work, and macOS may request fresh
  permissions. These integrations have not been comprehensively tested.
- GAMMA does not register itself as a handler for ordinary web/document links
  or `codex://` links. Existing associations remain with the vendor app.
- Updates are manual; app behavior still depends on internal startup options.

Verified: ordinary app launch selects the existing work directories, the app
server opens the work database, saved ChatGPT authentication remains present,
reopening uses one work instance, and Finder shows the GAMMA name/blue icon.
Both the vendor app and the customized copy pass signature verification.
Model requests and permission-dependent integrations are not part of this check.

## Original-app fallback

`~/Applications/ChatGPT Work.app` remains available as a fallback that runs the
unmodified vendor app. Quit GAMMA before switching to it; both select the same
work profile. Its running Dock identity is the ordinary ChatGPT name/icon.

Install or refresh the launcher:

```sh
python3 ~/cfg/Codex/app-profiles/install.py
```

The launcher runs the installed, signed ChatGPT app with two storage overrides:

| Data | Work location |
| --- | --- |
| Codex login, settings, local conversations | `~/Library/Application Support/ChatGPT Profiles/Work/codex` |
| Electron app state and browser sessions | `~/Library/Application Support/ChatGPT Profiles/Work/app` |

It sets `CODEX_HOME`, `CODEX_ELECTRON_USER_DATA_PATH`, and `--user-data-dir`.
These startup paths were verified in ChatGPT 26.1027.30824, build 22943.
The installed app uses the same three overrides for its separate demo launch.
The explicit Electron data directory also enables the app's per-profile
single-instance lock on macOS, so reopening Work reuses that work instance.

These are internal app options, not a documented public multi-account feature;
recheck after updates if behavior changes. The launcher uses the installed app
directly, so there is no second application binary to update or re-sign.

For the fallback, both instances may appear as ChatGPT in the Dock and menus.
GAMMA has the separate Dock identity, though internal app menus may still use
ChatGPT. Check the account menu before use.

The work profile starts fresh: no personal credentials, conversations, plugins,
or configuration are copied. This separates app/account state, not macOS file
access: both instances still run as the same macOS user and can access permitted
local files, repository instructions, and globally discovered skills.
Profile data and credentials live outside this dotfiles directory.

To remove a launcher/app, move the corresponding item from `~/Applications`
to Trash after quitting it.
The profile data remains at the locations above for later reuse.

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
