import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart' as web;
import 'picked_trip_file.dart';

Future<PickedTripFile?> pickTripTextFilePlatform() async {
  final completer = Completer<PickedTripFile?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = '.txt,.md,.json,.csv,text/plain';

  input.onChange.listen((_) async {
    final files = input.files;
    if (files == null || files.length == 0) {
      if (!completer.isCompleted) completer.complete(null);
      return;
    }
    final file = files.item(0);
    if (file == null) {
      if (!completer.isCompleted) completer.complete(null);
      return;
    }
    try {
      final textJs = await file.text().toDart;
      if (!completer.isCompleted) {
        completer.complete(
          PickedTripFile(fileName: file.name, content: textJs.toDart),
        );
      }
    } catch (_) {
      if (!completer.isCompleted) completer.complete(null);
    }
  });

  input.click();
  return completer.future;
}
