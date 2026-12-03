import 'dart:async';

import 'package:flutter/material.dart';

class SiganNotifier extends ChangeNotifier {
  late Function() _getStateItem;

  SiganNotifier(Function() getStateItem) {
    _getStateItem = getStateItem;
  }

  void clearInput() {
    _getStateItem().clear();
    debouncedNotifyListeners();
  }

  debouncedNotifyListeners() {
    _debounce.cancel();

    _debounce = Timer(
      const Duration(milliseconds: DEBOUNCE_TIME),
      () => notifyListeners(),
    );
  }

  getStateItem() {
    return _getStateItem();
  }
}
