import 'package:flutter/material.dart';
import '../models/media_model.dart';

class SelectionProvider with ChangeNotifier {
  bool _isSelectionMode = false;
  final Set<String> _selectedIds = {};

  bool get isSelectionMode => _isSelectionMode;
  Set<String> get selectedIds => _selectedIds;
  int get selectedCount => _selectedIds.length;

  void enterSelectionMode(String initialId) {
    _isSelectionMode = true;
    _selectedIds.add(initialId);
    notifyListeners();
  }

  void exitSelectionMode() {
    _isSelectionMode = false;
    _selectedIds.clear();
    notifyListeners();
  }

  void toggleSelection(String id) {
    if (_selectedIds.contains(id)) {
      _selectedIds.remove(id);
      if (_selectedIds.isEmpty) {
        _isSelectionMode = false;
      }
    } else {
      _selectedIds.add(id);
    }
    notifyListeners();
  }

  bool isSelected(String id) => _selectedIds.contains(id);

  void toggleAll(List<MediaModel> items) {
    bool allSelected = items.every((i) => _selectedIds.contains(i.id));
    if (allSelected) {
      _selectedIds.clear();
      _isSelectionMode = false;
    } else {
      _selectedIds.addAll(items.map((i) => i.id));
    }
    notifyListeners();
  }

  void deselectAll() {
    _selectedIds.clear();
    notifyListeners();
  }
}
