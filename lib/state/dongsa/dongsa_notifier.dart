import 'package:material_ui/material_ui.dart';

class DongsaNotifier with ChangeNotifier {
  late Function() _getStateItem;

  DongsaNotifier(Function() getStateItem) {
    _getStateItem = getStateItem;
  }

  getActive() {
    return _getStateItem();
  }
}
