import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../core/constants/api_constants.dart';
import 'auth_service.dart';

class WebSocketService {
  static final WebSocketService _instance = WebSocketService._internal();
  factory WebSocketService() => _instance;
  WebSocketService._internal();

  WebSocketChannel? _channel;
  final StreamController<Map<String, dynamic>> _messageController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get messages => _messageController.stream;
  
  bool _isConnected = false;
  bool get isConnected => _isConnected;

  Future<void> connect() async {
    // If already connected, do nothing
    if (_isConnected) return;

    // If there is a stale channel, close it first
    if (_channel != null) {
      debugPrint("WS: Closing stale channel before new connection.");
      disconnect();
    }

    final token = await AuthService().getToken();
    if (token == null) {
      debugPrint("WS: Cannot connect, no token found.");
      return;
    }

    final wsBaseUrl = ApiConstants.baseUrl
        .replaceAll("http://", "ws://")
        .replaceAll("https://", "wss://")
        .replaceAll("/api/", "/ws/notifications/");
    
    // Ensure no double slashes at the end
    final cleanWsUrl = wsBaseUrl.endsWith("/") ? wsBaseUrl : "$wsBaseUrl/";
    final wsUrl = "$cleanWsUrl?token=$token";

    try {
      debugPrint("WS: Connecting to $wsUrl");
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));
      
      _isConnected = true;
      
      _channel!.stream.listen(
        (message) {
          debugPrint("WS: Received: $message");
          final data = jsonDecode(message);
          _messageController.add(data);
        },
        onDone: () {
          debugPrint("WS: Connection closed.");
          _isConnected = false;
          _reconnect();
        },
        onError: (error) {
          debugPrint("WS: Error: $error");
          _isConnected = false;
          _reconnect();
        },
      );
    } catch (e) {
      debugPrint("WS: Connection failed: $e");
      _isConnected = false;
      _reconnect();
    }
  }

  void _reconnect() {
    Future.delayed(const Duration(seconds: 5), () {
      if (!_isConnected) {
        debugPrint("WS: Attempting to reconnect...");
        connect();
      }
    });
  }

  void disconnect() {
    _channel?.sink.close();
    _isConnected = false;
  }
}
