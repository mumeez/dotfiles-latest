local colors = require("colors")

-- Abyssal Dock: floating translucent Void Black bar with subtle 1px Benthic border
-- topmost = "on" keeps every SketchyBar module 100% clickable in the notch;
-- menubar_toggle automatically hides SketchyBar when you push to the top bezel (y=0)
-- so the native macOS menu bar slides down cleanly, then restores SketchyBar when you move away.
sbar.bar({
  height = 38,
  y_offset = 0,
  color = colors.bar.bg,
  padding_right = 6,
  padding_left = 6,
  margin = 8,
  corner_radius = 8,
  border_width = 1,
  border_color = colors.bar.border,
  topmost = "on",
  hidden = "off",
})

sbar.exec("killall menubar_toggle >/dev/null 2>&1; $CONFIG_DIR/helpers/menubar_toggle &")
