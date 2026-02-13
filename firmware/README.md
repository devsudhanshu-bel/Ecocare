# EcoCare – ESP32 + Raspberry Pi Control System

## Overview

Industrial conveyor inspection system using:

- ESP32 (real-time hardware controller)
- Raspberry Pi (AI + camera + dashboard)

The architecture enforces hardware-level safety, deterministic control,
and modular firmware structure.

---

## Repository Structure

firmware/esp32 → Real-time embedded firmware  
raspberry_pi/ → AI + dashboard services  
docs/ → Full system documentation  
hardware/ → Pin mapping and safety references  

---

## Core Principles

- Safety-first architecture
- Non-blocking firmware
- Deterministic state machine
- Strict pin mapping
- Pi never directly controls hardware

---

## Boot Sequence

1. ESP boots
2. Motors disabled
3. Laser OFF
4. ESP_READY sent
5. Pi enables system
6. Conveyor begins operation

---

## Safety Enforcement

Emergency Stop overrides everything.

Laser beam interruption halts conveyor immediately.

No software command can bypass safety.
