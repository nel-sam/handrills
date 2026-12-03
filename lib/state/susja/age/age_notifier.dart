import 'dart:async';

import 'package:flutter/material.dart';

class AgeNotifier extends ChangeNotifier {
  late Function() _getStateItem;

  AgeNotifier(Function() getStateItem) {
    _getStateItem = getStateItem;
  }

  getStateItem() {
    return _getStateItem();
  }
}
