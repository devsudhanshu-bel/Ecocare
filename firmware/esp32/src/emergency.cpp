#include <Arduino.h>
#include "config.h"
#include "state_machine.h"
#include "serial_protocol.h"

// Minimal ISR: set a volatile flag and defer heavy work to main context.
volatile bool emergencyFlag = false;

void IRAM_ATTR emergencyISR() {
    emergencyFlag = true;
}

void emergencyInit() {
    pinMode(EMERGENCY_PIN, INPUT_PULLUP);
    attachInterrupt(digitalPinToInterrupt(EMERGENCY_PIN),
                    emergencyISR,
                    FALLING);
}

// Call from main loop to handle deferred emergency processing.
void emergencyHandle() {
    if (!emergencyFlag) return;
    emergencyFlag = false;

    // Perform non-ISR-safe operations in main context
    changeState(STATE_EMERGENCY_STOP);
    sendEvent("EVENT EMERGENCY_BUTTON");
}
