import 'dart:io';
import 'package:flutter_driver/flutter_driver.dart';
import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async => integrationDriver(
  driver: await FlutterDriver.connect(logCommunicationToFile: false),
  onScreenshot: (name, bytes, [args]) async {
    final directory = Directory('artifacts/reference-ui')
      ..createSync(recursive: true);
    await File('${directory.path}/$name.png').writeAsBytes(bytes);
    return true;
  },
);
