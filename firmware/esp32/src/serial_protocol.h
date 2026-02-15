#ifndef SERIAL_PROTOCOL_H
#define SERIAL_PROTOCOL_H

void serialInit();
void sendEvent(const char* msg);
void checkIncomingCommands();

#endif
