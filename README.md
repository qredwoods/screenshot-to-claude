# cc-screenshot

A fork of [Dave Shanley's excellent Hammerspoon script](https://quobix.com/articles/screenshots-with-claude-code/) for auto-pasting screenshots into Claude Code, adapted to work with macOS Terminal.app instead of Ghostty.

All credit for the concept, architecture, and original implementation goes to [Dave Shanley](https://quobix.com). This repo just swaps in Terminal.app as the target and adjusts the hotkey.

## How it works

Dave's original script does the clever work:

1. Press the hotkey from any application
2. Select a screen region (same crosshair as Cmd+Shift+4)
3. The screenshot is captured to the clipboard
4. Hammerspoon focuses your terminal window and pastes it into Claude Code automatically

Read [Dave's writeup](https://quobix.com/articles/screenshots-with-claude-code/) for the full explanation.

## What's different here

- **Terminal.app** instead of Ghostty
- **Ctrl+Shift+4** instead of Cmd+Shift+6 — chosen for ergonomic similarity to the built-in macOS screenshot shortcut Cmd+Shift+4 (same hand position, just Ctrl instead of Cmd). You should pick whatever hotkey works best for your keyboard and workflow.

## Setup

1. Install Hammerspoon:
   ```
   brew install hammerspoon
   ```

2. Open Hammerspoon and grant it **Accessibility** permissions (System Settings > Privacy & Security > Accessibility).

3. Copy the config:
   ```
   cp init.lua ~/.hammerspoon/init.lua
   ```

4. Reload the config from the Hammerspoon console or menubar icon.

## Changing the hotkey

Edit the `hs.hotkey.bind` line in `init.lua`:

```lua
-- Example: change to Cmd+Shift+6 (Dave's original)
hs.hotkey.bind({"cmd", "shift"}, "6", function()
```

Avoid keys already used by macOS:
- Cmd+Shift+3 — full screenshot
- Cmd+Shift+4 — region screenshot
- Cmd+Shift+5 — screenshot/recording toolbar

## Using a different terminal

Change the app name in `findTerminal()` and the `window.filter`. See [Dave's original article](https://quobix.com/articles/screenshots-with-claude-code/) for the Ghostty version, or adapt for iTerm2:

```lua
local function findTerminal()
    return hs.application.find("iTerm2") or
           hs.application.find("com.googlecode.iterm2")
end
local windowFilter = hs.window.filter.new("iTerm2")
```

## Credits

All credit to [Dave Shanley](https://quobix.com) for the [original implementation and writeup](https://quobix.com/articles/screenshots-with-claude-code/).
