#include <Arduino.h>
#include "config.h"
#include "state_machine.h"
#include "motor_control.h"
#include "serial_protocol.h"

bool lastBeamState = HIGH;
unsigned long debounceTime = 0;
unsigned long productStartTime = 0;

void laserInit() {
    pinMode(LASER_PIN, OUTPUT);
    pinMode(LDR_PIN, INPUT);
    digitalWrite(LASER_PIN, LOW);
}

void laserDetection() {

    if (systemState != STATE_RUNNING) return;

    bool currentState = digitalRead(LDR_PIN);

    if (currentState != lastBeamState) {
        debounceTime = millis();
    }

    if ((millis() - debounceTime) > DEBOUNCE_DELAY_MS) {

        if (currentState == LOW && lastBeamState == HIGH) {

            sendEvent("EVENT LASER_BLOCKED");
            changeState(STATE_PRODUCT_DETECTED);
            productStartTime = millis();
        }
    }

    lastBeamState = currentState;
}

void productProcessingManager() {

    if (systemState != STATE_PRODUCT_DETECTED) return;

    if (millis() - productStartTime >= CAPTURE_WINDOW_MS) {
        changeState(STATE_RUNNING);
    }
}
