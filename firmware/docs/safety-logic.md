# System Safety Logic (Non-Negotiable)

## Priority Order

1. Emergency Stop Button
2. Laser Beam Interruption
3. Fault Conditions
4. Raspberry Pi Commands

---

## On Any Safety Trigger

ESP32 must:

- Disable motors immediately
- Turn Laser OFF (if emergency)
- Turn Red LED ON
- Notify Raspberry Pi
- Require manual reset

Safety enforcement occurs entirely on ESP32.
