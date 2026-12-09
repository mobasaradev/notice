import 'dart:async';
import 'dart:io';

/// Whether the device can reach the internet right now.
///
/// The mock API has no real server, so it uses this to behave like one:
/// with the network off, requests fail and the app shows its error state.
Future<bool> deviceIsOnline() async {
  try {
    final result = await InternetAddress.lookup(
      'example.com',
    ).timeout(const Duration(seconds: 3));
    return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
  } on SocketException {
    return false;
  } on TimeoutException {
    return false;
  }
}
