import 'package:flutter_test/flutter_test.dart';
import 'package:joblink/core/config/env.dart';
import 'package:joblink/features/auth/domain/auth_user.dart';

void main() {
  AuthUser user(String? photo) => AuthUser.fromJson({
    'id': 1,
    'email': 'a@b.mn',
    'role': 'seeker',
    'photo': photo,
  });

  test('a photo path becomes a full URL on the API', () {
    expect(user('/media/a.jpg').photo, '${Env.apiUrl}/media/a.jpg');
    expect(user('https://cdn.mn/a.jpg').photo, 'https://cdn.mn/a.jpg');
    expect(user(null).photo, isNull);
  });
}
