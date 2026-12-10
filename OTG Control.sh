#!/bin/bash
# Author: YourName (@yourusername)
# License: MIT
# Device: Miniloong Pocket 1 (RK3566) - dArkOS
# Description: Toggle USB OTG Host mode and 5V power output (GPIO 23) with auto-detection and step-by-step feedback.

GPIO_NUM="23"
GPIO_PATH="/sys/class/gpio/gpio${GPIO_NUM}"

msg() {
    echo "[OTG Control] $1"
}

pause_notice() {
    local text="$1"
    if command -v whiptail >/dev/null 2>&1 && [ -n "${TERM:-}" ]; then
        whiptail --title "OTG Control" --msgbox "$text" 10 66
    else
        echo -e "\n$text"
        sleep 2
    fi
}

# Detect the otg_mode sysfs path automatically (preferring the standard RK3566 USB2 PHY path)
if [ -f "/sys/devices/platform/fe8a0000.usb2-phy/otg_mode" ]; then
    OTG_MODE_PATH="/sys/devices/platform/fe8a0000.usb2-phy/otg_mode"
else
    OTG_MODE_PATH=$(find /sys/devices -maxdepth 4 -name "otg_mode" 2>/dev/null | head -n 1)
fi

if [ -z "$OTG_MODE_PATH" ] || [ ! -f "$OTG_MODE_PATH" ]; then
    msg "ERROR: OTG controller (otg_mode) was not found on this system."
    pause_notice "ERROR: Could not find otg_mode control on this device."
    exit 1
fi

msg "Detected OTG controller: $OTG_MODE_PATH"
msg "Step 1/4: Reading current OTG port mode..."
CURRENT_MODE=$(cat "$OTG_MODE_PATH" 2>/dev/null || echo "otg")

if [ "$CURRENT_MODE" = "host" ]; then
    msg "Current mode: HOST. Starting safe shutdown sequence..."

    if [ -d "$GPIO_PATH" ]; then
        msg "Step 2/4: Turning off 5V output (GPIO ${GPIO_NUM} -> 0)..."
        echo 0 | sudo tee "${GPIO_PATH}/value" > /dev/null
    else
        msg "Step 2/4: GPIO ${GPIO_NUM} was already inactive."
    fi

    msg "Step 3/4: Switching USB controller back to default OTG mode..."
    echo otg | sudo tee "$OTG_MODE_PATH" > /dev/null

    msg "Step 4/4: Done!"
    pause_notice "OTG DISABLED (Default OTG mode / 5V OFF).\n5V output is no longer forced on and host mode is released."
else
    msg "Current mode: OTG. Starting USB Host + 5V activation..."

    if [ ! -d "$GPIO_PATH" ]; then
        msg "Step 2/4: Exporting GPIO ${GPIO_NUM}..."
        echo "$GPIO_NUM" | sudo tee /sys/class/gpio/export > /dev/null
    else
        msg "Step 2/4: GPIO ${GPIO_NUM} is already exported."
    fi

    msg "Step 3/4: Setting GPIO ${GPIO_NUM} as output and enabling 5V..."
    echo out | sudo tee "${GPIO_PATH}/direction" > /dev/null
    echo 1 | sudo tee "${GPIO_PATH}/value" > /dev/null

    msg "Step 4/4: Switching USB controller to HOST mode..."
    echo host | sudo tee "$OTG_MODE_PATH" > /dev/null

    pause_notice "OTG ENABLED (HOST mode + 5V ON).\nWARNING: Never plug a charger into the top OTG port!\nAlways charge using the bottom port."
fi
