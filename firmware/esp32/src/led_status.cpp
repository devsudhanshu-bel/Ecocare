#include <Arduino.h>
#include "config.h"
#include "state_machine.h"

void ledInit() {
    pinMode(LED_GREEN, OUTPUT);
    pinMode(LED_YELLOW, OUTPUT);
    pinMode(LED_RED, OUTPUT);
}

void updateLEDs() {

    digitalWrite(LED_GREEN,  systemState == STATE_IDLE);
    digitalWrite(LED_YELLOW, systemState == STATE_PRODUCT_DETECTED);
    digitalWrite(LED_RED,    systemState == STATE_EMERGENCY_STOP);
}
