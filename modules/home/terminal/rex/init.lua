-- Managed by nix-config: modules/home/terminal/rex/init.lua
-- Rex: tmux-like keybindings
-- Prefix: Ctrl+A
--
-- Keep this file platform-neutral. Bind only actions every Rex client offers.
-- Copy mode keeps Rex's built-in tmux vi keys; prefix+[ only enters it.

-- Tabs: n/p move down/up the tab list, Tab opens Rex's tab/anything picker.
rex.bind("ctrl+a>n", "client.tab.next")
rex.bind("ctrl+a>p", "client.tab.previous")
rex.bind("ctrl+a>tab", "pane.go_to")
rex.bind("ctrl+a>shift+n", "session.new")
rex.bind("ctrl+a>shift+x", "client.tab.close")
rex.bind("ctrl+a>r", "client.tab.rename")
rex.bind("ctrl+a>shift+r", "session.rename")

-- Split panes
rex.bind("ctrl+a>shift+\\", "pane.split", {
  direction = "right",
})
rex.bind("ctrl+a>\\", "pane.split", {
  direction = "down",
})

-- Vim-style pane navigation
rex.bind("ctrl+a>h", "pane.focus", {
  direction = "left",
})
rex.bind("ctrl+a>j", "pane.focus", {
  direction = "down",
})
rex.bind("ctrl+a>k", "pane.focus", {
  direction = "up",
})
rex.bind("ctrl+a>l", "pane.focus", {
  direction = "right",
})

-- Resize panes without a mode: tmux's arrow keys plus shift+hjkl
rex.bind("ctrl+a>left", "pane.resize", {
  direction = "left",
  amount = 5,
})
rex.bind("ctrl+a>right", "pane.resize", {
  direction = "right",
  amount = 5,
})
rex.bind("ctrl+a>up", "pane.resize", {
  direction = "up",
  amount = 5,
})
rex.bind("ctrl+a>down", "pane.resize", {
  direction = "down",
  amount = 5,
})
rex.bind("ctrl+a>shift+h", "pane.resize", {
  direction = "left",
  amount = 5,
})
rex.bind("ctrl+a>shift+j", "pane.resize", {
  direction = "down",
  amount = 5,
})
rex.bind("ctrl+a>shift+k", "pane.resize", {
  direction = "up",
  amount = 5,
})
rex.bind("ctrl+a>shift+l", "pane.resize", {
  direction = "right",
  amount = 5,
})

-- Zoom and close
rex.bind("ctrl+a>enter", "pane.zoom")
rex.bind("ctrl+a>x", "pane.close")

-- Copy mode, tmux style: prefix+[ enters, prefix+] pastes
rex.bind("ctrl+a>[", "pane.copy_mode.enter")
rex.bind("ctrl+a>]", "pane.paste")

-- Sessions
rex.bind("ctrl+a>s", "session.switch")

-- Send Ctrl+A to the terminal
rex.bind("ctrl+a>ctrl+a", "pane.send_key", {
  key = "ctrl+a",
})
