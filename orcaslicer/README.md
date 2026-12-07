# orcaslicer

Dialed-in **OrcaSlicer 2.5+** profiles for an **Elegoo Neptune 4 Pro** running **stock Elegoo Klipper firmware**, a **0.4mm stainless steel nozzle**, and a **Textured PEI** build plate.

> **Privacy note:** `print_host` (local printer LAN IP) is intentionally stripped from the machine JSON in this public repository. Re-enter your printer IP in OrcaSlicer's Wi-Fi / Connection icon after restoring on a new machine.

## Included Profiles

### Machine (`machine/`)
- **`Elegoo Neptune 4 Pro 0.4 SS.json`** — Inherits from OrcaSlicer's latest `Elegoo Neptune 4 Pro 0.4 nozzle` (retaining dual-zone bed auto-shutoff `M141 S0`, stock Klipper start/end G-code, `elegoolink` host support, and COLPIC thumbnails). Sets `nozzle_type: stainless_steel`, direct-drive retraction (`0.6mm @ 45 mm/s`), `Auto Lift` Z-hop (`0.4mm`), and wipe on retract (`1.2mm`).

### Filaments (`filament/`) — Tuned for 0.4mm Stainless Steel
Stainless steel conducts heat much slower than brass, so nozzle temps are bumped **+10–20°C**, max volumetric flow is capped conservatively, and cooling is moderated to prevent brittle layer adhesion.

| Profile | Nozzle (1st / Main) | Textured PEI Bed | Max Vol. Speed | Part Cooling | Rear Aux Fan Switch |
|---|---|---|---|---|---|
| `SUNLU PLA Matte @N4Pro 0.4 SS` | `235°C` / `235°C` | `60°C` / `60°C` | `11 mm³/s` | `65–85%` (`100%` overhangs) | **ON** |
| `SUNLU PLA+ 2.0 @N4Pro 0.4 SS` | `235°C` / `230°C` | `60°C` / `60°C` | `14 mm³/s` | `70–90%` (`100%` overhangs) | **ON** |
| `SUNLU PETG @N4Pro 0.4 SS` | `265°C` / `260°C` | `80°C` / `75°C` | `10 mm³/s` | `20–40%` (`70%` overhangs) | **OFF** |

> **Neptune 4 Pro Rear Fan Bar Note:** On stock Elegoo Klipper, the rear 4-fan gantry blower tracks `M106` and has a physical ON/OFF switch on the back of the fan bar. Flip it **OFF** when printing PETG so layers bond hot and strong.

### Process Presets (`process/`) — Modern OrcaSlicer 2.5 Features
All three presets inherit from Elegoo's latest N4Pro presets and enable **Arachne walls**, **Conditional Contour Scarf Seams**, **Inner/Outer/Inner wall order**, **Precise Outer Wall**, **Staggered Inner Seams**, **Wipe on Loops**, **Avoid Crossing Walls**, **Auto Tree Supports** (build plate only), and Klipper **Exclude Object**.

| Profile | Layer | Walls | Infill (Non-Crossing) | Outer Wall Speed / Accel | Best For |
|---|---|---|---|---|---|
| `0.20mm Balanced @N4Pro 0.4 SS` | `0.20mm` | 3 | `15%` Cross Hatch | `100 mm/s` · `3000 mm/s²` | Everyday prints |
| `0.16mm Quality @N4Pro 0.4 SS` | `0.16mm` | 3 | `15%` Gyroid | `70 mm/s` · `2000 mm/s²` | Cosmetic / detailed parts (adds Precise Z) |
| `0.20mm Strong @N4Pro 0.4 SS` | `0.20mm` | 4 | `25%` Gyroid | `80 mm/s` · `2500 mm/s²` | Mechanical / functional parts (adds Precise Z + Strong Tree supports) |

## Calibration Checklist (Per Filament)

Per-filament Pressure Advance (`enable_pressure_advance`) is left disabled (`0`) so the printer safely uses your Klipper `printer.cfg` default until calibrated. Whenever you want to dial a spool in even further, run OrcaSlicer's top-bar **Calibration** menu in this exact order:

1. **Temperature Tower** — Confirm the strongest, cleanest temp for your stainless nozzle (test snapping a couple of bridges/layers to confirm it isn't brittle).
2. **Flow Rate (Pass 1 → Pass 2)** — Dial in `filament_flow_ratio` for smooth, gap-free top surfaces.
3. **Pressure Advance (Pattern or Line)** — Enable `Pressure advance` in the filament preset and enter your crispest corner value (typical N4Pro direct-drive range: `0.018–0.030` for PLA, `0.030–0.050` for PETG).
4. **Max Flowrate (Volumetric Speed)** — Find where under-extrusion or matte dulling starts through the stainless nozzle, then set `filament_max_volumetric_speed` to ~80–85% of that limit.

## Restoring on a New Machine

1. Install OrcaSlicer (`brew install --cask orcaslicer`) and complete initial setup for **Elegoo Neptune 4 Pro (0.4 nozzle)** plus the **SUNLU** system filaments (`SUNLU PLA Matte`, `SUNLU PLA+ 2.0`, `SUNLU PETG`).
2. Quit OrcaSlicer, then copy the JSON files into your active OrcaSlicer user preset directory:
   - **macOS:** `~/Library/Application Support/OrcaSlicer/user/default/{machine,filament,process}/` (or your logged-in account UUID folder under `user/`)
   - **Linux:** `~/.config/OrcaSlicer/user/default/{machine,filament,process}/`
3. Reopen OrcaSlicer, select **`Elegoo Neptune 4 Pro 0.4 SS`**, click the **Wi-Fi / Connection** icon next to the printer name, and enter your printer's local IP address.
