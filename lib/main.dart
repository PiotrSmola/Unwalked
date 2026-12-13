import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/database.dart';
import 'core/device.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    Boot(
      open: () async {
        final dir = await walkChannel.invokeMethod<String>('directory');
        return WalkDatabase(
          NativeDatabase.createInBackground(File('$dir/progress.sqlite')),
        );
      },
    ),
  );
}
