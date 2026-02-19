#include <Arduino.h>
#include "config.h"
#include "state_machine.h"
#include "emergency.h"
#include "motor_control.h"
#include "laser_detection.h"
#include "serial_protocol.h"
#include "led_status.h"

void setup() {
    Serial.begin(115200);
    delay(1000);
    
    emergencyInit();
    motorInit();
    laserInit();
    serialInit();
    ledInit();
}

void loop() {
    // Handle deferred ISR work as early as possible
    emergencyHandle();

    conveyorEngine();
    laserDetection();
    productProcessingManager();
    checkIncomingCommands();
    updateLEDs();
}
