# Serial Protocol Specification

## Baud Rate
115200

## Direction
ESP32 → Raspberry Pi

---

## Boot Messages
ESP_BOOT
ESP_INIT
ESP_READY

---

## State Messages
STATE IDLE
STATE RUNNING
STATE PRODUCT_DETECTED
STATE PAUSED
STATE EMERGENCY_STOP

---

## Event Messages
EVENT LASER_BLOCKED
EVENT EMERGENCY_BUTTON

---

## Raspberry Pi Requirements

- Must ignore ESP32 bootloader logs.
- Must not send unsafe override commands.
- Must handle repeated state messages gracefully.
