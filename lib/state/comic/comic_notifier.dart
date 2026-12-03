import 'dart:async';

import 'package:flutter/material.dart';

class ComicNotifier with ChangeNotifier {
  late Function() _getStateItem;

  ComicNotifier(Function() getStateItem) {
    _getStateItem = getStateItem;
  }

  getActive() {
    return _getStateItem();
  }
}
