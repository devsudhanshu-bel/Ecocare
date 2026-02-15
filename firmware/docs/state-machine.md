# State Machine Design

## States

- STATE_IDLE
- STATE_RUNNING
- STATE_PRODUCT_DETECTED
- STATE_PAUSED
- STATE_EMERGENCY_STOP

---

## State Transition Rules

### STATE_IDLE
Motors disabled.
Laser OFF.
Green LED ON.

Transition:
→ STATE_RUNNING (Pi command)

---

### STATE_RUNNING
Motors enabled.
Laser ON.
Conveyor active.

Transitions:
→ STATE_PRODUCT_DETECTED (beam interruption)
→ STATE_EMERGENCY_STOP (button press)

---

### STATE_PRODUCT_DETECTED
Motors disabled.
Yellow LED ON.
Laser remains ON.

3-second capture window active.

Transition:
→ STATE_RUNNING (after timer expires)

---

### STATE_EMERGENCY_STOP
Motors disabled immediately.
Laser OFF.
Red LED ON.

Requires manual reset.
