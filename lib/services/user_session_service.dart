/// ------------------------------------------------------------
/// SellTrack
/// File: user_session_service.dart
/// Module: Authentication
/// Purpose: One User = One Active Device
/// ------------------------------------------------------------

import 'package:cloud_firestore/cloud_firestore.dart';

import 'auth_session_service.dart';

class UserSessionService {
  UserSessionService._();

  static final UserSessionService instance =
      UserSessionService._();

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _sessions =>
      _firestore.collection('user_sessions');

  // ==========================================================
  // CLAIM LOGIN SESSION
  //
  // Returns:
  // true  = this device successfully owns the session
  // false = another device is currently active
  //
  // Firestore transaction prevents two devices from claiming
  // the same User simultaneously.
  // ==========================================================

  Future<bool> claimSession({
    required String userCode,
  }) async {
    final normalizedUser =
        userCode.trim().toUpperCase();

    if (normalizedUser.isEmpty) {
      return false;
    }

    final deviceId =
        await AuthSessionService.instance.getDeviceId();

    final ref = _sessions.doc(normalizedUser);

    return await _firestore.runTransaction<bool>(
      (transaction) async {
        final snapshot =
            await transaction.get(ref);

        if (snapshot.exists) {
          final data = snapshot.data() ?? {};

          final active =
              data['active'] == true;

          final existingDevice =
              data['device_id']?.toString() ?? '';

          // This device already owns the session.
          if (active &&
              existingDevice == deviceId) {
            transaction.set(
              ref,
              {
                'user_code': normalizedUser,
                'active': true,
                'device_id': deviceId,
                'last_seen':
                    FieldValue.serverTimestamp(),
              },
              SetOptions(merge: true),
            );

            return true;
          }

          // Another device owns the session.
          if (active &&
              existingDevice.isNotEmpty &&
              existingDevice != deviceId) {
            return false;
          }
        }

        // No active session -> claim it.
        transaction.set(
          ref,
          {
            'user_code': normalizedUser,
            'active': true,
            'device_id': deviceId,
            'login_time':
                FieldValue.serverTimestamp(),
            'last_seen':
                FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );

        return true;
      },
    );
  }

  // ==========================================================
  // RELEASE SESSION
  //
  // Only the device that owns the session can release it.
  // ==========================================================

  Future<void> releaseSession({
    required String userCode,
  }) async {
    final normalizedUser =
        userCode.trim().toUpperCase();

    if (normalizedUser.isEmpty) {
      return;
    }

    final deviceId =
        await AuthSessionService.instance.getDeviceId();

    final ref = _sessions.doc(normalizedUser);

    await _firestore.runTransaction<void>(
      (transaction) async {
        final snapshot =
            await transaction.get(ref);

        if (!snapshot.exists) {
          return;
        }

        final data = snapshot.data() ?? {};

        final existingDevice =
            data['device_id']?.toString() ?? '';

        if (existingDevice != deviceId) {
          // Do NOT release another device's session.
          return;
        }

        transaction.set(
          ref,
          {
            'active': false,
            'last_logout':
                FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      },
    );
  }

  // ==========================================================
  // CHECK CURRENT SESSION
  // ==========================================================

  Future<bool> isCurrentDeviceActive({
    required String userCode,
  }) async {
    final normalizedUser =
        userCode.trim().toUpperCase();

    final deviceId =
        await AuthSessionService.instance.getDeviceId();

    final snapshot =
        await _sessions.doc(normalizedUser).get();

    if (!snapshot.exists) {
      return false;
    }

    final data = snapshot.data() ?? {};

    return data['active'] == true &&
        data['device_id'] == deviceId;
  }
}