// ignore_for_file: file_names

import 'package:get_storage/get_storage.dart';

class SessionManager {

  final box = GetStorage();

  setValue(String key, value)  {
    return box.write(key, value);
  }

  getValue(String key) {
    return box.read(key);
  }
/*  getValue(String key) async {
    return await box.read(key);
  }*/

  removeValue(String key) {
    return box.remove(key);
  }
}