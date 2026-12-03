import 'dart:async';

import 'package:flutter/material.dart';

class DongsaNotifier with ChangeNotifier {
  late Function() _getStateItem;

  DongsaNotifier(Function() getStateItem) {
    _getStateItem = getStateItem;
  }

  getActive() {
    return _getStateItem();
  }
}
