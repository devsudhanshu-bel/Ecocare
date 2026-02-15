#include <Arduino.h>
#include "config.h"
#include "state_machine.h"

unsigned long lastStepTime = 0;
bool stepState = false;

// Forward declarations
void enableMotors();
void disableMotors();

void motorInit() {

    pinMode(ENABLE_PIN, OUTPUT);
    pinMode(STEP1_PIN, OUTPUT);
    pinMode(DIR1_PIN, OUTPUT);
    pinMode(STEP2_PIN, OUTPUT);
    pinMode(DIR2_PIN, OUTPUT);

    digitalWrite(DIR1_PIN, HIGH);
    digitalWrite(DIR2_PIN, HIGH);

    disableMotors();
}

void enableMotors() {
    digitalWrite(ENABLE_PIN, LOW);
}

void disableMotors() {
    digitalWrite(ENABLE_PIN, HIGH);
}

void conveyorEngine() {

    if (systemState != STATE_RUNNING) return;

    unsigned long now = micros();

    if (now - lastStepTime >= STEP_INTERVAL_US) {
        lastStepTime = now;
        stepState = !stepState;

        digitalWrite(STEP1_PIN, stepState);
        digitalWrite(STEP2_PIN, stepState);
    }
}
