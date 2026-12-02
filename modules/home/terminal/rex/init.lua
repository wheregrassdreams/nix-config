-- Managed by nix-config: modules/home/terminal/rex/init.lua
-- Rex: tmux-like keybindings
-- Prefix: Ctrl+A opens the "prefix" mode for one shortcut, like tmux.
--
-- Keep this file platform-neutral: the same file is deployed on macOS and, from
-- WSL, to the Windows app, so behavior must not depend on the host that
-- installs it. Only reaching the input method differs between them, and that is
-- resolved while the file loads.
--
-- Copy mode keeps Rex's built-in tmux vi keys; prefix+[ only enters it.

-- tmux parity: select the English (US) layout when the prefix opens, so an
-- input method cannot swallow the key that follows. im-select is optional; a
-- machine without it still gets a working prefix.
--
-- The switch is fire-and-forget: waiting for the process costs about two
-- seconds on Windows, which would delay the prefix mode.
local switchToEnglish
do
  local function readable(path)
    local file = io.open(path, "rb")
    if file then
      file:close()
      return true
    end
    return false
  end

  local function firstReadable(paths)
    for _, path in ipairs(paths) do
      if readable(path) then
        return path
      end
    end
  end

  local detached = {
    stdout = false,
    stderr = false,
    detach = true,
  }

  if package.config:sub(1, 1) == "\\" then
    -- Windows: im-select.exe takes a locale id and is not packaged here, so the
    -- module README documents installing it at %USERPROFILE%\bin.
    --
    -- im-select is a console program, and starting one from Rex allocates a
    -- console window that steals focus from the client. A hidden launcher
    -- script started by wscript.exe, which is a GUI program, avoids that
    -- window.
    local home = os.getenv("USERPROFILE")
    local imSelect = home and firstReadable({ home .. "\\bin\\im-select.exe" })
    if imSelect then
      local helper = home .. "\\bin\\rex-im-select.vbs"
      local script = io.open(helper, "w")
      if script then
        script:write(
          'CreateObject("WScript.Shell").Run """' .. imSelect .. '"" 1033", 0, False\r\n'
        )
        script:close()
        switchToEnglish = function()
          rex.exec.start({ "wscript.exe", helper }, detached)
        end
      end
    end
  else
    -- macOS: im-select takes a layout id. It comes from Homebrew or from
    -- nixpkgs; the module README documents both. No console window appears, so
    -- the executable runs directly.
    local home = os.getenv("HOME") or ""
    local imSelect = firstReadable({
      "/opt/homebrew/bin/im-select",
      "/usr/local/bin/im-select",
      home .. "/.nix-profile/bin/im-select",
      "/run/current-system/sw/bin/im-select",
    })
    if imSelect then
      switchToEnglish = function()
        rex.exec.start({ imSelect, "com.apple.keylayout.ABC" }, detached)
      end
    end
  end
end

rex.action {
  name = "prefix",
  title = "Prefix",
  description = "Select the English layout, then open the prefix mode.",
  run = function(ctx)
    if switchToEnglish then
      switchToEnglish()
    end
    if ctx and ctx.client_id then
      rex.client.queue("client.mode.enter", { name = "prefix" })
    end
  end,
}

-- Runs one client action and leaves the prefix mode, like a tmux prefix table.
rex.action {
  name = "pre",
  title = "Run prefix command",
  args = {
    action = "string",
    args = "object?",
  },
  run = function(ctx, argv)
    if ctx and ctx.client_id then
      rex.client.queue(argv.action, argv.args)
      rex.client.queue("client.mode.exit", {})
    end
  end,
}

rex.bind("ctrl+a", "prefix")

local bindings = {
  { "n", "client.tab.new" },
  { "tab", "pane.go_to" },
  { "shift+n", "session.new" },
  { "shift+x", "client.tab.close" },
  { "r", "client.tab.rename" },
  { "shift+r", "session.rename" },
  { "shift+\\", "pane.split", { direction = "right" } },
  { "\\", "pane.split", { direction = "down" } },
  { "h", "pane.focus", { direction = "left" } },
  { "j", "pane.focus", { direction = "down" } },
  { "k", "pane.focus", { direction = "up" } },
  { "l", "pane.focus", { direction = "right" } },
  { "left", "pane.resize", { direction = "left", amount = 5 } },
  { "right", "pane.resize", { direction = "right", amount = 5 } },
  { "up", "pane.resize", { direction = "up", amount = 5 } },
  { "down", "pane.resize", { direction = "down", amount = 5 } },
  { "shift+h", "pane.resize", { direction = "left", amount = 5 } },
  { "shift+j", "pane.resize", { direction = "down", amount = 5 } },
  { "shift+k", "pane.resize", { direction = "up", amount = 5 } },
  { "shift+l", "pane.resize", { direction = "right", amount = 5 } },
  { "enter", "pane.zoom" },
  { "x", "pane.close" },
  { "[", "pane.copy_mode.enter" },
  { "]", "pane.paste" },
  { "s", "session.switch" },
  { "ctrl+a", "pane.send_key", { key = "ctrl+a" } },
}

for _, binding in ipairs(bindings) do
  rex.bind("prefix/" .. binding[1], "pre", {
    action = binding[2],
    args = binding[3],
  })
end

-- Digit keys show a tab by its number, like tmux's window indexes.
for index = 1, 9 do
  rex.bind("prefix/" .. index, "pre", {
    action = "client.tab.goto",
    args = { index = index },
  })
end
