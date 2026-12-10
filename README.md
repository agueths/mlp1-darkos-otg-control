# Miniloong Pocket 1 — USB OTG Host & 5V Power Control (dArkOS)

A lightweight shell script for the **Miniloong Pocket 1 (RK3566)** running **dArkOS** that toggles the top USB-C OTG port between standard device/peripheral mode and **USB Host mode with 5V power output (`GPIO 23`)** directly from the EmulationStation menu.

This allows you to connect USB controllers, wireless 2.4GHz dongles, keyboards, mice, or a passive USB hub to play on a TV without needing an externally powered OTG adapter.

---

## ⚠️ Important Electrical Safety Warnings

Before using this script, read these hardware guidelines carefully:

1. **NEVER plug a charger into the top OTG port** while Host mode + 5V (`GPIO 23`) is enabled. Sending external power into a port actively outputting 5V can damage the console's USB/power circuitry.
2. **Always charge using the bottom USB-C port.**
3. **Connect the charger first (if playing on TV while charging):** If you plan to keep the console plugged into power during a TV session, connect the charger to the **bottom port first**, and only then run the script to enable OTG Host + 5V on the top port.
4. **Manual toggle by design:** This script intentionally avoids `udev` auto-switching so 5V power is never enabled unexpectedly when plugging cables into the top port.

---

## Installation

1. Download **`OTG Control.sh`** from this repository.
2. Copy the file to your dArkOS `tools` folder on your ROMs SD card:
   - **Dual SD setup:** `/roms2/tools/OTG Control.sh`
   - **Single SD setup:** `/roms/tools/OTG Control.sh`
3. Ensure the script has execution permissions (optional if copied to a FAT32/exFAT ROM partition, required if placed on an ext4 partition):
   ```bash
   chmod +x "/roms2/tools/OTG Control.sh"

## Credits & AI Assistance

This script was created with the assistance of **Gemini** (Google's AI), which helped structure the step-by-step feedback, sysfs `otg_mode` auto-detection, and safety prompts, while the hardware behavior, electrical precautions, and real-world testing on the **Miniloong Pocket 1** running **dArkOS** were guided and validated by the author.
