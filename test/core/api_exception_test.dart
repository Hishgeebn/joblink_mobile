import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:joblink/core/network/api_exception.dart';

DioException _error(Object? data, {int status = 400}) => DioException(
  requestOptions: RequestOptions(),
  response: Response(
    requestOptions: RequestOptions(),
    statusCode: status,
    data: data,
  ),
);

void main() {
  test('translates DRF detail and field errors', () {
    expect(
      ApiException.from(_error({'detail': 'Invalid or expired code.'})).message,
      'Код буруу эсвэл хугацаа нь дууссан байна.',
    );
    expect(
      ApiException.from(
        _error({
          'email': ['A user with this email already exists.'],
        }),
      ).message,
      'Энэ имэйлтэй хэрэглэгч бүртгэлтэй байна.',
    );
    expect(
      ApiException.from(
        _error({
          'new_password': ['This password is too common.'],
        }),
      ).message,
      'Хэт энгийн нууц үг байна.',
    );
  });

  test('a message the API already wrote in Mongolian is shown as is', () {
    const detail = 'Та энэ зарын талаар мэдээлсэн байна. Админ шалгаж байна.';
    expect(ApiException.from(_error({'detail': detail})).message, detail);
    expect(
      ApiException.from(_error({'detail': detail}, status: 429)).statusCode,
      429,
    );
  });

  test('no response means a network problem; unknown text a generic error', () {
    final offline = DioException(
      requestOptions: RequestOptions(),
      type: DioExceptionType.connectionError,
    );
    expect(
      ApiException.from(offline).message,
      contains('Сервертэй холбогдож чадсангүй'),
    );
    expect(
      ApiException.from(_error({'detail': 'Something new'})).message,
      'Алдаа гарлаа. Дахин оролдоно уу.',
    );
  });
}
