# Personal and work ChatGPT instances

The ordinary `/Applications/ChatGPT.app` remains the personal instance, with
its existing login and data. Open `~/Applications/ChatGPT Work.app` for the
work instance and sign in with the work account there. Both can run together.
The work launcher is also suitable for Spotlight or a Finder shortcut.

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

Both running instances may still appear as ChatGPT in the Dock and app menus.
The distinct name applies to the launcher. Check the account menu before use;
setting different appearance themes can help distinguish the windows.
Use the Work launcher whenever reopening the work profile.

The work profile starts fresh: no personal credentials, conversations, plugins,
or configuration are copied. This separates app/account state, not macOS file
access: both instances still run as the same macOS user and can access permitted
local files, repository instructions, and globally discovered skills.
Profile data and credentials live outside this dotfiles directory.

To remove the launcher, move `~/Applications/ChatGPT Work.app` to Trash.
The profile data remains at the locations above for later reuse.
