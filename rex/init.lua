-- Rex init — stock keybindings only.
--
-- This file used to hold what Rex's first-run migration wrote from tmux,
-- kitty, Ghostty and Herdr: a tmux-style "ctrl+b then key" sequence layer,
-- a "repeat" mode, and several remapped kitty chords. All of it is gone, so
-- Rex's own shortcuts now apply exactly as shipped. The previous contents are
-- kept alongside this file as init.lua.migrated-backup.
--
--   cmd+k                             change session
--   cmd+t                             new tab
--   ctrl+tab / ctrl+shift+tab         next / previous tab
--   cmd+1 .. cmd+9                    go to tab
--   cmd+d / shift+cmd+d               split right / split down
--   shift+cmd+left / shift+cmd+up     split left / split up
--   cmd+w                             close pane, then tab, then window
--   alt+cmd+w                         close tab
--   alt+cmd+arrows                    focus pane
--   cmd+] / cmd+[                     focus next / previous pane
--   shift+cmd+enter                   zoom pane
--   alt+cmd+enter                     float pane
--   ctrl+cmd+f                        fullscreen
--   cmd+,                             settings
--   cmd+shift+p                       command palette
--   cmd+p                             go to anything
--   shift+cmd+c                       copy mode
--   cmd+f                             find
--
-- Pane resize is not a Rex default, so these four are the only bindings in
-- this file. The ctrl+shift+cmd family is clear of everything else on this
-- machine: Rex uses cmd, AeroSpace uses alt, tinycast's hyper is ctrl+alt+cmd,
-- and Vorssaint uses alt+shift+cmd.
rex.bind("ctrl+shift+cmd+left",  "pane.resize", { amount = 1, direction = "left" })
rex.bind("ctrl+shift+cmd+right", "pane.resize", { amount = 1, direction = "right" })
rex.bind("ctrl+shift+cmd+up",    "pane.resize", { amount = 1, direction = "up" })
rex.bind("ctrl+shift+cmd+down",  "pane.resize", { amount = 1, direction = "down" })
