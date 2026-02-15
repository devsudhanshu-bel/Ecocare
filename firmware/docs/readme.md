# ESP32 Firmware – Validation & Flashing Guide

This document defines the required validation flow before deploying firmware to hardware.

---

# 1️⃣ Functional Validation Flow

The system must follow this exact runtime sequence:

1. Power ON
2. ESP32 boots
3. ESP sends:
   - ESP_BOOT
   - ESP_INIT
   - ESP_READY
4. Raspberry Pi sends: ENABLE
5. Conveyor begins running
6. Laser beam is interrupted
7. Motors stop immediately
8. ESP sends:
   - EVENT LASER_BLOCKED
   - STATE_PRODUCT_DETECTED
9. 3-second capture timer runs
10. ESP transitions to:
    - STATE_RUNNING
11. Conveyor resumes
12. Emergency button pressed
13. Immediate transition to:
    - STATE_EMERGENCY_STOP
14. Motors disabled instantly
15. Laser OFF
16. Red LED ON

If this sequence holds exactly, the system is functionally correct.

---

# 2️⃣ Before Flashing – Build Verification

Build firmware using PlatformIO:

```bash
pio run
