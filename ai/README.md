# AI Detection Engine

This directory contains the AI processing logic designed to run on a Raspberry Pi for real-time object detection.

## Structure

- `models/`: Pre-trained weights and model architecture files (e.g., .tflite, .onnx, .h5).
- `src/`: Inference scripts and data processing pipelines.

## Role in EcoCare

The AI engine captured images from the edge sensors, identifies material types (Metals, Plastics, etc.), and transmits detection data to the Backend API.
