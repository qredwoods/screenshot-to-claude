-- https://quobix.com/articles/screenshots-with-claude-code/
-- ============================================================================
-- Screenshot to Claude Code
-- ============================================================================
-- Captures a screen selection and automatically pastes it into Claude Code
-- running in Terminal.app. Press Ctrl+Shift+4 from any application.
--
-- State: prevents multiple screenshots from running simultaneously
local screenshotInProgress = false

-- State: tracks the most recently focused Terminal window so we can paste
-- to the correct window even when triggering from another application
local lastTerminalWindow = nil

-- Resets the in-progress flag. Centralized to ensure all code paths
-- properly release the lock, preventing the hotkey from getting stuck.
local function resetFlag()
    screenshotInProgress = false
end

-- Finds Terminal.app by name or bundle ID.
local function findTerminal()
    return hs.application.find("Terminal") or
           hs.application.find("com.apple.Terminal")
end

-- Validates that a window reference is still valid and usable.
local function isValidWindow(window)
    return window and window:application() and window:isStandard()
end

-- Window Tracking
local windowFilter = hs.window.filter.new("Terminal")

-- Track when a Terminal window gains focus
windowFilter:subscribe(hs.window.filter.windowFocused, function(window)
    if isValidWindow(window) then
        lastTerminalWindow = window
    end
end)

-- Clean up stale references when windows are closed.
windowFilter:subscribe(hs.window.filter.windowDestroyed, function(window)
    if lastTerminalWindow == window then
        lastTerminalWindow = nil
    end
end)

-- Pastes the clipboard contents into the target Terminal window.
local function pasteToTerminal()
    local targetWindow = lastTerminalWindow

    -- If tracked window is no longer valid, find any valid Terminal window
    if not isValidWindow(targetWindow) then
        local terminal = findTerminal()
        if terminal then
            local windows = terminal:allWindows()
            for _, win in ipairs(windows) do
                if isValidWindow(win) then
                    targetWindow = win
                    break
                end
            end
        end
    end

    if not isValidWindow(targetWindow) then
        resetFlag()
        return
    end

    targetWindow:focus()

    -- Wait for window to fully activate, then send Ctrl+V to paste
    hs.timer.doAfter(0.5, function()
        if isValidWindow(targetWindow) then
            hs.eventtap.keyStroke({"ctrl"}, "v")
        end
        resetFlag()
    end)
end

-- Callback invoked when screencapture command completes.
local function onScreenshotComplete(exitCode)
    if exitCode ~= 0 then
        resetFlag()
        return
    end

    hs.timer.doAfter(0.1, pasteToTerminal)
end

-- ----------------------------------------------------------------------------
-- Hotkey Binding
-- ----------------------------------------------------------------------------
-- Ctrl+Shift+4: Trigger screenshot selection, auto-paste to Terminal
--
-- screencapture flags:
--   -c : Send capture to clipboard (not file)
--   -s : Interactive selection mode
--   -x : Disable capture sound

hs.hotkey.bind({"ctrl", "shift"}, "4", function()
    if screenshotInProgress then return end
    screenshotInProgress = true

    local task = hs.task.new("/usr/sbin/screencapture", onScreenshotComplete, {"-c", "-s", "-x"})
    if not task:start() then
        resetFlag()
    end
end)
