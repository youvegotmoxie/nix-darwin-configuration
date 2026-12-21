---@diagnostic disable: undefined-global
-- https://www.superlogical.com/rex/docs/customize/keyboard-shortcuts
-- Tmux-style binds, ctrl+a leader (re-implements Ghostty keybinds from ghostty_config)
rex.mode("tmux", { exclusive = true })
rex.bind("ctrl+a", "client.mode.enter", { name = "tmux", once = true })

-- Focus, move, and resize panes
local motions = { { "h", "left" }, { "j", "down" }, { "k", "up" }, { "l", "right" } }
for _, m in ipairs(motions) do
    local key, motion = m[1], m[2]
    rex.bind("tmux/" .. key, "pane.focus", { direction = motion })
    rex.bind("tmux/ctrl+" .. key, "pane.move", { direction = motion })
    rex.bind("tmux/shift+" .. key, "pane.resize", { direction = motion, amount = 10 })
end

-- Splits
rex.bind("tmux/-", "pane.split", { direction = "down" })
rex.bind("tmux/shift+\\", "pane.split", { direction = "right" })
rex.bind("tmux/x", "pane.close")

-- Zoom and equalize
rex.bind("tmux/z", "pane.zoom")
rex.bind("tmux/e", "pane.balance")

-- Tabs
rex.bind("tmux/n", "client.tab.next")
rex.bind("tmux/p", "client.tab.previous")
rex.bind("tmux/c", "client.tab.new")
rex.bind("tmux/shift+x", "client.tab.close")

-- Sessions
rex.bind("tmux/shift+c", "session.new")
rex.bind("tmux/space", "session.next")
rex.bind("tmux/shift+space", "session.previous")

-- Send a literal ctrl+a
rex.bind("tmux/ctrl+a", "pane.send_key", { key = "ctrl+a" })

-- Shortcuts recorded in Rex
rex.bind("cmd+p", "client.palette.toggle")
