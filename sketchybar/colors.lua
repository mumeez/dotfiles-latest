-- Eldritch Abyss (Darker) Color Palette
-- https://github.com/eldritch-theme/eldritch
return {
  -- Core Eldritch Abyss surfaces
  void     = 0xff171928, -- Void Black (primary dark surface)
  deep_sea = 0xff252738, -- Deep Sea Grey (tile background)
  benthic  = 0xff353746, -- Benthic Surface (subtle borders/dividers)
  hadal    = 0xff474852, -- Hadal Overlay (muted/inactive)
  specter  = 0xffd8e6e6, -- Pale Specter (primary text)

  -- Eldritch Abyss accents
  green    = 0xff2dcc82, -- Phosphor Green (primary accent)
  teal     = 0xff0396b3, -- Abyssal Teal (cool secondary)
  rune     = 0xff506299, -- Forgotten Rune (purple/blue border accent)
  amber    = 0xffd4a666, -- Amber Ichor (warning / medium load)
  pink     = 0xffd154a1, -- Dreamrot Pink (alert / high load)

  -- Semantic aliases (keeps compatibility with existing widgets)
  black       = 0xff171928,
  white       = 0xffd8e6e6,
  grey        = 0xff6e7385,
  muted       = 0xff474852,
  blue        = 0xff0396b3,
  yellow      = 0xffd4a666,
  orange      = 0xffd4a666,
  red         = 0xffd154a1,
  magenta     = 0xff506299,
  accent      = 0xff2dcc82,
  transparent = 0x00000000,

  bar = {
    bg     = 0xee171928,
    border = 0xff353746,
  },
  popup = {
    bg     = 0xf2171928,
    border = 0xff506299,
  },
  bg1 = 0xff252738, -- Tile surface (Deep Sea Grey)
  bg2 = 0xff353746, -- Border / elevated surface (Benthic Surface)

  with_alpha = function(color, alpha)
    if alpha > 1.0 or alpha < 0.0 then return color end
    return (color & 0x00ffffff) | (math.floor(alpha * 255.0) << 24)
  end,
}
