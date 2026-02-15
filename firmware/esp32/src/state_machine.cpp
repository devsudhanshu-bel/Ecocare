#include <Arduino.h>
#include "state_machine.h"
#include "config.h"
#include "motor_control.h"
#include "serial_protocol.h"

volatile system_state_t systemState = STATE_IDLE;

void changeState(system_state_t newState) {

 if (systemState == newState) return;

    systemState = newState;

    switch(newState) {

        case STATE_IDLE:
            disableMotors();
            digitalWrite(LASER_PIN, LOW);
            sendEvent("STATE IDLE");
            break;

        case STATE_RUNNING:
            enableMotors();
            digitalWrite(LASER_PIN, HIGH);
            sendEvent("STATE RUNNING");
            break;

        case STATE_PRODUCT_DETECTED:
            disableMotors();
            sendEvent("STATE PRODUCT_DETECTED");
            break;

        case STATE_EMERGENCY_STOP:
            disableMotors();
            digitalWrite(LASER_PIN, LOW);
            sendEvent("STATE EMERGENCY_STOP");
            break;

        default:
            break;
    }
}
