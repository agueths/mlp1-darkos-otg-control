#!/bin/bash
if [ "$(cat /sys/devices/platform/fe8a0000.usb2-phy/otg_mode 2>/dev/null)" = "host" ]; then
    if [ -d /sys/class/gpio/gpio23 ]; then
        echo 0 | sudo tee /sys/class/gpio/gpio23/value > /dev/null
    fi
    echo otg | sudo tee /sys/devices/platform/fe8a0000.usb2-phy/otg_mode > /dev/null
else
    if [ ! -d /sys/class/gpio/gpio23 ]; then
        echo 23 | sudo tee /sys/class/gpio/export > /dev/null
    fi
    echo out | sudo tee /sys/class/gpio/gpio23/direction > /dev/null
    echo 1 | sudo tee /sys/class/gpio/gpio23/value > /dev/null
    echo host | sudo tee /sys/devices/platform/fe8a0000.usb2-phy/otg_mode > /dev/null
fi
