import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:uber_type_driver/config/app_config.dart';
import 'package:uber_type_driver/features/trip/view/trip.dart';
import 'package:uber_type_driver/helpers/sp_helper.dart';
import 'package:uber_type_driver/utils/sp_keys.dart' as sp_keys;

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    debugPrint('FCM background message received: ${message.data}');
  } catch (e) {
    debugPrint('FCM background handler error: $e');
  }
}

class FcmHelper {
  static bool _initialized = false;
  static bool isTripScreenOpen = false;
  static Map<String, dynamic>? _pendingRideData;

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _rideChannel =
      AndroidNotificationChannel(
    'ride_requests',
    'Ride Requests',
    description: 'Incoming ride request notifications',
    importance: Importance.max,
  );

  static Future<void> ensureFirebaseInitialized() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
    } catch (e) {
      debugPrint('Firebase.initializeApp skipped/failed: $e');
    }
  }

  static Future<void> init() async {
    if (_initialized) return;
    try {
      await ensureFirebaseInitialized();
      if (Firebase.apps.isEmpty) return;

      await _initLocalNotifications();

      final messaging = FirebaseMessaging.instance;
      await messaging.setAutoInitEnabled(true);
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // Foreground FCM message -> open ride request sheet directly
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint(
          'FCM foreground message => data: ${message.data}, '
          'title: ${message.notification?.title}, '
          'body: ${message.notification?.body}',
        );
        handleIncomingMessage(message, showNotificationWhenSkipped: false);
      });

      // Background notification tap -> open ride request sheet
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('FCM opened from background => data: ${message.data}');
        handleIncomingMessage(message);
      });

      // Terminated app launch from notification tap
      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        debugPrint(
          'FCM launched from terminated => data: ${initialMessage.data}',
        );
        _pendingRideData = extractRidePayload(initialMessage);
      }

      messaging.onTokenRefresh.listen((newToken) async {
        if (newToken.trim().isNotEmpty) {
          await SpHelper.saveString(sp_keys.keyFcmToken, newToken.trim());
          debugPrint('FCM Token refreshed => $newToken');
        }
      });

      _initialized = true;
      unawaited(getFcmToken(maxAttempts: 3));
    } catch (e) {
      debugPrint('FCM init skipped/failed: $e');
    }
  }

  static Future<void> _initLocalNotifications() async {
    try {
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings();
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );
      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (details) {
          if (details.payload != null && details.payload!.isNotEmpty) {
            try {
              final decoded = jsonDecode(details.payload!);
              if (decoded is Map) {
                openRideRequestScreen(Map<String, dynamic>.from(decoded));
              }
            } catch (_) {
              openRideRequestScreen(<String, dynamic>{});
            }
          }
        },
      );

      final androidPlugin =
          _localNotifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(_rideChannel);
    } catch (e) {
      debugPrint('Local notifications init failed: $e');
    }
  }

  static Future<void> handleIncomingMessage(
    RemoteMessage message, {
    bool showNotificationWhenSkipped = false,
  }) async {
    final payload = extractRidePayload(message);
    final opened = await openRideRequestScreen(payload);
    if (!opened && showNotificationWhenSkipped) {
      await _showLocalNotification(message, payload);
    }
  }

  static Map<String, dynamic> extractRidePayload(RemoteMessage message) {
    final Map<String, dynamic> result = {};
    final data = message.data;

    for (final entry in data.entries) {
      result[entry.key] = entry.value;
    }

    for (final nestedKey in ['ride', 'payload', 'data']) {
      final rawNested = data[nestedKey];
      if (rawNested is String && rawNested.trim().startsWith('{')) {
        try {
          final decoded = jsonDecode(rawNested);
          if (decoded is Map) {
            for (final entry in decoded.entries) {
              result[entry.key.toString()] = entry.value;
            }
          }
        } catch (_) {}
      } else if (rawNested is Map) {
        for (final entry in rawNested.entries) {
          result[entry.key.toString()] = entry.value;
        }
      }
    }

    if (message.notification != null) {
      result['notification_title'] ??= message.notification!.title;
      result['notification_body'] ??= message.notification!.body;
    }

    return result;
  }

  static Future<bool> openRideRequestScreen(
    Map<String, dynamic> rideData,
  ) async {
    final token = await SpHelper.getString(sp_keys.keyToken);
    if (token == null || token.trim().isEmpty) {
      _pendingRideData = rideData;
      return false;
    }

    final navState = AppConfig.navKey.currentState;
    if (navState == null) {
      _pendingRideData = rideData;
      return false;
    }

    if (isTripScreenOpen) {
      return false;
    }

    _pendingRideData = null;
    navState.pushNamed(
      TripScreen.routeName,
      arguments: rideData,
    );
    return true;
  }

  static Future<void> openPendingRideIfAny() async {
    final pending = _pendingRideData;
    if (pending == null) return;
    await openRideRequestScreen(pending);
  }

  static Future<void> _showLocalNotification(
    RemoteMessage message,
    Map<String, dynamic> payload,
  ) async {
    try {
      final title = message.notification?.title ??
          payload['title']?.toString() ??
          'New ride request';
      final body = message.notification?.body ??
          payload['body']?.toString() ??
          'Tap to view ride details';

      await _localNotifications.show(
        message.hashCode,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _rideChannel.id,
            _rideChannel.name,
            channelDescription: _rideChannel.description,
            importance: Importance.max,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: jsonEncode(payload),
      );
    } catch (e) {
      debugPrint('Failed to show local notification: $e');
    }
  }

  static Future<String> getFcmToken({int maxAttempts = 1}) async {
    final cached = await SpHelper.getString(sp_keys.keyFcmToken) ?? '';
    await ensureFirebaseInitialized();
    if (Firebase.apps.isEmpty) {
      return cached;
    }

    final messaging = FirebaseMessaging.instance;
    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        await messaging.setAutoInitEnabled(true);
        final token = await messaging.getToken();
        if (token != null && token.trim().isNotEmpty) {
          final trimmed = token.trim();
          await SpHelper.saveString(sp_keys.keyFcmToken, trimmed);
          debugPrint('FCM Token => $trimmed');
          return trimmed;
        }
      } catch (e) {
        debugPrint(
          'Failed to fetch FCM token (attempt $attempt/$maxAttempts): $e',
        );
        final isServiceNotAvailable =
            e.toString().contains('SERVICE_NOT_AVAILABLE');
        if (!isServiceNotAvailable || attempt == maxAttempts) {
          break;
        }
        await Future<void>.delayed(Duration(seconds: attempt * 2));
      }
    }
    return cached;
  }
}
