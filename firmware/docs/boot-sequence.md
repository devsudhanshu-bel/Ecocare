# Boot Sequence

## Expected Power-On Behavior

1. Power is applied.
2. ESP32 boots.
3. Motors are disabled.
4. Laser is OFF.
5. LEDs enter safe state.
6. ESP sends:
   - ESP_BOOT
   - ESP_INIT
   - ESP_READY

7. System remains in STATE_IDLE.
8. Raspberry Pi sends ENABLE command.
9. ESP transitions to STATE_RUNNING.

If Raspberry Pi crashes:
- ESP remains safe.
- Motors stay disabled unless explicitly enabled.
