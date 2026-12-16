import 'package:flutter/widgets.dart';

class SiganNotifier extends ChangeNotifier {
  late Function() _getStateItem;

  SiganNotifier(Function() getStateItem) {
    _getStateItem = getStateItem;
  }

  void clearInput() {
    _getStateItem().clear();
    notifyListeners();
  }

  getStateItem() {
    return _getStateItem();
  }
}
