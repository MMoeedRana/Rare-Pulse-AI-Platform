import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// Initialises Firebase only if platform config (google-services.json /
/// GoogleService-Info.plist) is present. Returns false otherwise, in which
/// case the app uses demo authentication and no remote push.
Future<bool> initFirebase() async {
  try {
    await Firebase.initializeApp();
    return true;
  } catch (_) {
    return false;
  }
}

enum PushStatus { notConfigured, ready, denied }

/// Prepares Firebase Cloud Messaging. Obtaining a token does NOT mean remote
/// push works: that also needs a server that sends messages.
class PushMessagingService {
  Future<PushStatus> init() async {
    try {
      final m = FirebaseMessaging.instance;
      final s = await m.requestPermission();
      if (s.authorizationStatus == AuthorizationStatus.denied) {
        return PushStatus.denied;
      }
      await m.register();
      return PushStatus.ready;
    } catch (_) {
      return PushStatus.notConfigured;
    }
  }
}
