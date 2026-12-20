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

-- Zed tasks as Rex actions
-- From the command palette or `rex do <name> cwd=...`.
local function active_app()
    local reply, err = rex.call("client.list", { kinds = { "app" } })
    if reply == nil then return nil, nil end
    local fallback
    for _, c in ipairs(reply.clients or {}) do
        local info = c.info or {}
        local session = c.session_ids and c.session_ids[1]
        if info.kind == "app"
            and (c.connection_state or "connected") == "connected"
            and session ~= nil then
            if info.platform == "macos" then return session, c.client_id end
            fallback = fallback or { session = session, client = c.client_id }
        end
    end
    if fallback then return fallback.session, fallback.client end
    return nil, nil
end

local function task_cwd(ctx, args)
    if args.cwd ~= nil then return args.cwd end
    if ctx.block_id ~= nil then
        local ok, cwd = pcall(rex.block.call, "com.superlogical.terminal", "pwd", {
            block_id = ctx.block_id,
        })
        if ok and cwd ~= nil and cwd.pwd ~= nil then
            return (cwd.pwd:gsub("^file://[^/]*", ""))
        end
    end
    return os.getenv("HOME")
end

local function run_task(ctx, args, title, command)
    local app_session, app_client = active_app()
    local session_id = ctx.session_id or app_session
    if session_id == nil then
        error("no Rex app is showing a session on this machine", 0)
    end

    pcall(rex.session.attach, { session_id = session_id })
    local win, err = rex.session.new_window {
        session_id   = session_id,
        window_label = title,
        layout       = rex.layout.block {
            flavor  = "com.superlogical.terminal.shell",
            options = {
                command = { "sh", "-c", command },
                cwd     = task_cwd(ctx, args),
                -- Keep the output around after the command exits; the tab is
                -- closed by hand.
                exit    = { on_completion = false },
            },
        },
    }
    if win == nil then error(err, 0) end
    local block_id = win.block_ids[1]
    rex.session.set_block_label {
        session_id = session_id,
        block_id   = block_id,
        label      = title,
    }

    if app_client ~= nil then
        pcall(rex.call, "client.perform", {
            client_id = app_client,
            action    = "session.select",
            args      = { session_id = session_id, window_id = win.window_id },
        })
    end
    return { window_id = win.window_id, block_id = block_id }
end

local function nix_task(name, title, command)
    rex.action {
        name        = name,
        title       = title,
        category    = "Nix",
        keywords    = "nix darwin nh flake rebuild",
        description = "New tab in the active session: " .. command,
        args        = { cwd = "string?" },
        run         = function(ctx, args)
            return run_task(ctx, args, title, command)
        end,
    }
end

nix_task("nix_update", "Update Nix Darwin",
    "nix flake update --option access-tokens github.com=$(cat ~/.creds.d/gh_token) && nix flake archive")
nix_task("nix_switch", "Nix Darwin Switch", "nh darwin switch --diff full .")
nix_task("nix_switch_dry", "Nix Darwin Switch (dry-run)", "nh darwin switch -n --diff full .")
nix_task("nix_clean", "Nix Clean Generations", "nh clean all -k 2 --no-direnv")
