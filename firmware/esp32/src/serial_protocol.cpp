#include <Arduino.h>
#include <string.h>
#include "serial_protocol.h"
#include "state_machine.h"

void serialInit() {
    // Serial already initialized in main; keep this as a no-op.
}

void sendEvent(const char* msg) {
    Serial.println(msg);
}

void checkIncomingCommands() {

    if (!Serial.available()) return;

    char buf[64];
    size_t len = Serial.readBytesUntil('\n', buf, sizeof(buf) - 1);
    if (len == 0) return;
    buf[len] = '\0';

    // Trim trailing CR/spaces
    int end = (int)len - 1;
    while (end >= 0 && (buf[end] == '\r' || buf[end] == ' ' || buf[end] == '\t')) {
        buf[end] = '\0';
        end--;
    }

    // Trim leading spaces
    int start = 0;
    while (buf[start] == ' ' || buf[start] == '\t') start++;

    const char* cmd = buf + start;

    if (strcmp(cmd, "ENABLE") == 0) {
        changeState(STATE_RUNNING);
    }
    else if (strcmp(cmd, "RESET") == 0) {
        changeState(STATE_IDLE);
    }
}
