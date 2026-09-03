import 'dart:io';

class NetworkService {
  NetworkService._();

  /// Kiểm tra có Internet hay không
  static Future<bool> hasInternet() async {
    try {
      final result = await InternetAddress.lookup(
        'google.com',
      );

      return result.isNotEmpty &&
          result.first.rawAddress.isNotEmpty;
    } on SocketException {
      return false;
    }
  }
}