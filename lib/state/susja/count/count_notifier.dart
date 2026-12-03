import 'dart:async';

import 'package:flutter/material.dart';

class CountNotifier with ChangeNotifier {
  late Function() _getStateItem;

  CountNotifier(Function() getStateItem) {
    _getStateItem = getStateItem;
  }

  getStateItem() {
    return _getStateItem();
  }
}
