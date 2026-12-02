-- Managed by nix-config: modules/home/terminal/rex/init.lua
-- Rex: tmux-like keybindings
-- Prefix: Ctrl+A opens the "prefix" mode for one shortcut, like tmux.
--
-- Keep this file platform-neutral. Copy mode keeps Rex's built-in tmux vi keys;
-- prefix+[ only enters it.

-- tmux parity: select the English (US) layout when the prefix opens, so an
-- input method cannot swallow the key that follows. im-select is optional; a
-- host without it still gets a working prefix. The Windows build is installed
-- by hand at %USERPROFILE%\bin\im-select.exe.
local imSelect
do
  local home = os.getenv("USERPROFILE")
  if home then
    local candidate = home .. "\\bin\\im-select.exe"
    local file = io.open(candidate, "rb")
    if file then
      file:close()
      imSelect = candidate
    end
  end
end

rex.action {
  name = "prefix",
  title = "Prefix",
  description = "Select the English layout, then open the prefix mode.",
  run = function(ctx)
    if imSelect then
      rex.exec({ imSelect, "1033" }, {
        stdout = false,
        stderr = false,
        timeout = 1,
      })
    end
    if ctx and ctx.client_id then
      rex.client.queue("client.mode.enter", {
        name = "prefix",
        once = true,
      })
    end
  end,
}

rex.bind("ctrl+a", "prefix")

-- Tabs: n/p move down/up the tab list, Tab opens Rex's go-to picker.
rex.bind("prefix/n", "client.tab.next")
rex.bind("prefix/p", "client.tab.previous")
rex.bind("prefix/tab", "pane.go_to")
rex.bind("prefix/shift+n", "session.new")
rex.bind("prefix/shift+x", "client.tab.close")
rex.bind("prefix/r", "client.tab.rename")
rex.bind("prefix/shift+r", "session.rename")

-- Split panes
rex.bind("prefix/shift+\\", "pane.split", {
  direction = "right",
})
rex.bind("prefix/\\", "pane.split", {
  direction = "down",
})

-- Vim-style pane navigation
rex.bind("prefix/h", "pane.focus", {
  direction = "left",
})
rex.bind("prefix/j", "pane.focus", {
  direction = "down",
})
rex.bind("prefix/k", "pane.focus", {
  direction = "up",
})
rex.bind("prefix/l", "pane.focus", {
  direction = "right",
})

-- Resize panes: tmux's arrow keys plus shift+hjkl
rex.bind("prefix/left", "pane.resize", {
  direction = "left",
  amount = 5,
})
rex.bind("prefix/right", "pane.resize", {
  direction = "right",
  amount = 5,
})
rex.bind("prefix/up", "pane.resize", {
  direction = "up",
  amount = 5,
})
rex.bind("prefix/down", "pane.resize", {
  direction = "down",
  amount = 5,
})
rex.bind("prefix/shift+h", "pane.resize", {
  direction = "left",
  amount = 5,
})
rex.bind("prefix/shift+j", "pane.resize", {
  direction = "down",
  amount = 5,
})
rex.bind("prefix/shift+k", "pane.resize", {
  direction = "up",
  amount = 5,
})
rex.bind("prefix/shift+l", "pane.resize", {
  direction = "right",
  amount = 5,
})

-- Zoom and close
rex.bind("prefix/enter", "pane.zoom")
rex.bind("prefix/x", "pane.close")

-- Copy mode, tmux style: prefix+[ enters, prefix+] pastes
rex.bind("prefix/[", "pane.copy_mode.enter")
rex.bind("prefix/]", "pane.paste")

-- Sessions
rex.bind("prefix/s", "session.switch")

-- Send Ctrl+A to the terminal
rex.bind("prefix/ctrl+a", "pane.send_key", {
  key = "ctrl+a",
})
