#ifndef STATE_MACHINE_H
#define STATE_MACHINE_H

typedef enum {
    STATE_IDLE,
    STATE_RUNNING,
    STATE_PRODUCT_DETECTED,
    STATE_PAUSED,
    STATE_EMERGENCY_STOP
} system_state_t;

extern volatile system_state_t systemState;

void changeState(system_state_t newState);

#endif
