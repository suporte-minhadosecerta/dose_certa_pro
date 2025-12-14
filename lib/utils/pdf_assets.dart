import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;

Future<Uint8List> loadAppLogoBytes() async {
  final bd = await rootBundle.load('assets/branding/logo_app.png');
  return bd.buffer.asUint8List();
}
