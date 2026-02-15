#include <Arduino.h>
#include "serial_protocol.h"
#include "state_machine.h"

void serialInit() {
    Serial.begin(115200);
}

void sendEvent(const char* msg) {
    Serial.println(msg);
}

void checkIncomingCommands() {

    if (!Serial.available()) return;

    String cmd = Serial.readStringUntil('\n');
    cmd.trim();

    if (cmd == "ENABLE") {
        changeState(STATE_RUNNING);
    }
    else if (cmd == "RESET") {
        changeState(STATE_IDLE);
    }
}
