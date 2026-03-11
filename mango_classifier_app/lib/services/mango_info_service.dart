// lib/services/mango_info_service.dart
import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/mango_info.dart';
import '../constants/constants.dart';

class MangoInfoService {
  Map<String, dynamic> _localInfo = {};

  Future<void> loadLocalInfo() async {
    final jsonString = await rootBundle.loadString(mangoInfoPath);
    _localInfo = json.decode(jsonString);
  }

  MangoInfo getMangoInfo(String name) {
    if (_localInfo.containsKey(name)) {
      return MangoInfo.fromJson(_localInfo[name]);
    }
    return MangoInfo.unknown(name);
  }
}
