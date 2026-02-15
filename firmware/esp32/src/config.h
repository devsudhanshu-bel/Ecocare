#ifndef CONFIG_H
#define CONFIG_H

// Laser + LDR
#define LASER_PIN        32
#define LDR_PIN          33

// Motors (A4988)
#define ENABLE_PIN       4

#define STEP1_PIN        14
#define DIR1_PIN         12

#define STEP2_PIN        13
#define DIR2_PIN         15

// Emergency
#define EMERGENCY_PIN    34

// Status LEDs
#define LED_GREEN        25
#define LED_YELLOW       26
#define LED_RED          27

// Timing
#define STEP_INTERVAL_US 1000
#define CAPTURE_WINDOW_MS 3000
#define DEBOUNCE_DELAY_MS 30

#endif
