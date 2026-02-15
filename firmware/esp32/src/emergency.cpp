#include <Arduino.h>
#include "config.h"
#include "state_machine.h"
#include "serial_protocol.h"

void IRAM_ATTR emergencyISR() {
    changeState(STATE_EMERGENCY_STOP);
    sendEvent("EVENT EMERGENCY_BUTTON");
}

void emergencyInit() {
    pinMode(EMERGENCY_PIN, INPUT_PULLUP);
    attachInterrupt(digitalPinToInterrupt(EMERGENCY_PIN),
                    emergencyISR,
                    FALLING);
}
