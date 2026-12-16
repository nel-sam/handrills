import 'package:material_ui/material_ui.dart';

class CountNotifier with ChangeNotifier {
  late Function() _getStateItem;

  CountNotifier(Function() getStateItem) {
    _getStateItem = getStateItem;
  }

  getStateItem() {
    return _getStateItem();
  }
}
