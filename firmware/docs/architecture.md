# System Architecture

## 1. Overview

The system consists of two independent but coordinated controllers:

- ESP32 → Real-Time Controller
- Raspberry Pi → High-Level Controller

The ESP32 handles all time-critical and safety-related operations.
The Raspberry Pi handles AI processing, camera capture, and dashboard logic.

---

## 2. Controller Responsibilities

### ESP32 (Real-Time Layer)

Responsible for:

- Stepper motor control (A4988 ×2)
- Laser + LDR beam-break detection
- Emergency stop monitoring (highest priority)
- WS2812 LED control
- Status LED indicators
- Serial communication with Raspberry Pi

Design Characteristics:
- Non-blocking firmware
- Interrupt-driven safety logic
- Deterministic state machine
- Hardware-first safety enforcement

---

### Raspberry Pi (High-Level Layer)

Responsible for:

- Serial listener service
- Camera capture (3-second window)
- AI inference / image processing
- Web dashboard
- Command transmission to ESP32

The Pi NEVER directly manipulates hardware pins.

---

## 3. Communication Architecture

Physical: UART0 (3.3V logic)

Baud Rate: 115200

ESP → Pi messages:
- ESP_BOOT
- ESP_INIT
- ESP_READY
- STATE RUNNING
- STATE PRODUCT_DETECTED
- STATE EMERGENCY_STOP
- EVENT LASER_BLOCKED
- EVENT EMERGENCY_BUTTON

Pi must ignore bootloader logs.

---

## 4. Safety Priority Order

1. Emergency Stop Button
2. Laser Beam Interruption
3. Load / Fault Conditions
4. Raspberry Pi Commands

No software command may override safety triggers.
