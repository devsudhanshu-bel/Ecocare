# ESP32 Pin Mapping (DO NOT CHANGE)

## Laser + LDR

Laser Enable → GPIO 32  
LDR Digital Output → GPIO 33  

---

## Emergency Stop

Emergency Button → GPIO 34  
Mode: INPUT_PULLUP  
LOW = Triggered  

---

## Stepper Drivers (A4988)

ENABLE → GPIO 4  

Motor 1:
STEP → GPIO 14  
DIR → GPIO 12  

Motor 2:
STEP → GPIO 13  
DIR → GPIO 15  

RST + SLP tied to +5V  
MS1, MS2, MS3 → GND (Full-step mode)

---

## Status LEDs

Green → GPIO 25  
Yellow → GPIO 26  
Red → GPIO 27  

Each LED uses 330 Ω resistor.
