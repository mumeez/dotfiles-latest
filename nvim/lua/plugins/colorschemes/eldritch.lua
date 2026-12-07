-- https://github.com/eldritch-theme/eldritch.nvim
local colors = require("config.colors")

return {
  "eldritch-theme/eldritch.nvim",
  lazy = true,
  name = "eldritch",
  opts = {
    transparent = true,
    styles = {
      sidebars = "transparent",
      floats = "transparent",
    },
    on_colors = function(global_colors)
      local color_definitions = {
        bg = colors["linkarzu_color10"],
        fg = colors["linkarzu_color14"],
        selection = colors["linkarzu_color16"],
        comment = colors["linkarzu_color09"],
        red = colors["linkarzu_color08"],
        orange = colors["linkarzu_color06"],
        yellow = colors["linkarzu_color05"],
        green = colors["linkarzu_color02"],
        purple = colors["linkarzu_color04"],
        cyan = colors["linkarzu_color03"],
        pink = colors["linkarzu_color01"],
        bright_red = colors["linkarzu_color08"],
        bright_green = colors["linkarzu_color02"],
        bright_yellow = colors["linkarzu_color05"],
        bright_blue = colors["linkarzu_color04"],
        bright_magenta = colors["linkarzu_color01"],
        bright_cyan = colors["linkarzu_color03"],
        bright_white = colors["linkarzu_color14"],
        menu = colors["linkarzu_color10"],
        visual = colors["linkarzu_color16"],
        gutter_fg = colors["linkarzu_color16"],
        nontext = colors["linkarzu_color16"],
        white = colors["linkarzu_color14"],
        black = colors["linkarzu_color10"],
        git = {
          change = colors["linkarzu_color03"],
          add = colors["linkarzu_color02"],
          delete = colors["linkarzu_color11"],
        },
        gitSigns = {
          change = colors["linkarzu_color03"],
          add = colors["linkarzu_color02"],
          delete = colors["linkarzu_color11"],
        },
        bg_dark = colors["linkarzu_color13"],
        bg_highlight = colors["linkarzu_color17"],
        terminal_black = colors["linkarzu_color13"],
        fg_dark = colors["linkarzu_color14"],
        fg_gutter = colors["linkarzu_color13"],
        dark3 = colors["linkarzu_color13"],
        dark5 = colors["linkarzu_color13"],
        bg_visual = colors["linkarzu_color16"],
        dark_cyan = colors["linkarzu_color03"],
        magenta = colors["linkarzu_color01"],
        magenta2 = colors["linkarzu_color01"],
        magenta3 = colors["linkarzu_color01"],
        dark_yellow = colors["linkarzu_color05"],
        dark_green = colors["linkarzu_color02"],
      }
      for key, value in pairs(color_definitions) do
        global_colors[key] = value
      end
    end,
    on_highlights = function(highlights)
      local highlight_definitions = {
        DiffChange = { bg = colors["linkarzu_color03"], fg = "black" },
        DiffDelete = { bg = colors["linkarzu_color11"], fg = "black" },
        DiffAdd = { bg = colors["linkarzu_color02"], fg = "black" },
        TelescopeResultsDiffDelete = { bg = colors["linkarzu_color01"], fg = "black" },
        CursorLine = { bg = colors["linkarzu_color13"] },
        LineNr = { fg = colors["linkarzu_color16"] },
        BlinkCmpKindDict = { fg = colors["linkarzu_color16"] },
        Cursor = { bg = colors["linkarzu_color24"] },
        lCursor = { bg = colors["linkarzu_color24"] },
        CursorIM = { bg = colors["linkarzu_color24"] },
        ["@markup.strong"] = { fg = colors["linkarzu_color24"], bold = true },
        ["@markup.raw.markdown_inline"] = { fg = colors["linkarzu_color01"] },
        Folded = { bg = "NONE" },
      }
      for key, value in pairs(highlight_definitions) do
        highlights[key] = value
      end
    end,
  },
}
