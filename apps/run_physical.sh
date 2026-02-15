#!/bin/bash

# Find local IP address
if [[ "$OSTYPE" == "darwin"* ]]; then
    LOCAL_IP=$(ipconfig getifaddr en0)
else
    LOCAL_IP=$(hostname -I | awk '{print $1}')
fi

echo "Detected Local IP: $LOCAL_IP"
echo "Running EcoCare with BACKEND_IP=$LOCAL_IP..."

flutter run --dart-define=BACKEND_IP=$LOCAL_IP
