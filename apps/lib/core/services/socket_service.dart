import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:flutter/foundation.dart';
import '../constants/api_constants.dart';

class SocketService {
  late io.Socket _socket;

  Function(dynamic)? onDetectionNew;

  void init() {
    _socket = io.io(
      ApiConstants.socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );

    _socket.connect();

    _socket.onConnect((_) {
      debugPrint('Socket Connected');
    });

    _socket.onDisconnect((_) {
      debugPrint('Socket Disconnected');
    });

    _socket.on('detection:new', (data) {
      if (onDetectionNew != null) {
        onDetectionNew!(data);
      }
    });
  }

  void disconnect() {
    _socket.disconnect();
  }
}
