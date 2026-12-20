import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/config/env.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/l10n/tr.dart';

/// Gets a Google ID token for the API from the platform's Google sign-in.
class GoogleAuthService {
  bool _initialized = false;

  GoogleSignIn get _google => GoogleSignIn.instance;

  /// The ID token, or null if the user closed the Google prompt.
  Future<String?> idToken() async {
    if (Env.googleServerClientId.isEmpty) {
      throw ApiException(tr('Google-ээр нэвтрэх тохиргоо хийгдээгүй байна.'));
    }
    if (!_initialized) {
      await _google.initialize(
        serverClientId: Env.googleServerClientId,
        clientId:
            defaultTargetPlatform == TargetPlatform.iOS &&
                Env.googleIosClientId.isNotEmpty
            ? Env.googleIosClientId
            : null,
      );
      _initialized = true;
    }
    try {
      final account = await _google.authenticate();
      final token = account.authentication.idToken;
      if (token == null) {
        throw ApiException(tr('Google-ээс нэвтрэх түлхүүр ирсэнгүй.'));
      }
      return token;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        return null;
      }
      throw ApiException(
        tr('Google-ээр нэвтэрч чадсангүй. Дахин оролдоно уу.'),
      );
    }
  }

  /// So the next sign-in asks which account to use.
  Future<void> signOut() async {
    if (_initialized) await _google.signOut();
  }
}
