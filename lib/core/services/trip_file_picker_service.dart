import 'picked_trip_file.dart';
import 'trip_file_picker_stub.dart'
    if (dart.library.js_interop) 'trip_file_picker_web.dart';

class TripFilePickerService {
  Future<PickedTripFile?> pickTextFile() {
    return pickTripTextFilePlatform();
  }
}
