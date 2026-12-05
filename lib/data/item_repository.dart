import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import '../models/base_model.dart';
import '../models/item.dart';
import '../data/api_service.dart';

class ItemRepository extends ChangeNotifier {
  static final ItemRepository _instance = ItemRepository._internal();
  factory ItemRepository() => _instance;
  ItemRepository._internal();

  static final ItemRepository repository = ItemRepository();

  final List<Item> _items = [];

  List<Item> get items => List.unmodifiable(_items);

  Future<void> fetchItems({int? projectId}) async {
    try {
      final List<Map<String, dynamic>> maps = await ApiService().getItems(projectId: projectId);
      _items.clear();
      for (var map in maps) {
        _items.add(Item(
          id: (map['id'] as num).toInt(),
          title: ItemTitle(value: map['title'] as String, editorSource: EditorSource(sourceType: SourceType.USER, name: "API")),
          priority: (map['priority'] as num?)?.toInt() ?? 0,
          progressStatus: _mapProgressStatus(map['progressStatus'] as String?),
          itemType: _parseItemType(map['itemType'] as String?),
          projectId: (map['projectId'] as num?)?.toInt(),
          parentId: (map['parentId'] as num?)?.toInt(),
        ));
      }
      notifyListeners();
    } catch (e) {
      dev.log("Error fetching items: $e");
    }
  }

  ProgressStatus _mapProgressStatus(String? status) {
    switch (status?.toUpperCase()) {
      case 'BACKLOG': return ProgressStatus.BACKLOG;
      case 'SELECTED': return ProgressStatus.SELECTED;
      case 'IN_PROGRESS': return ProgressStatus.IN_PROGRESS;
      case 'COMPLETED': return ProgressStatus.COMPLETED;
      case 'ARCHIVED': return ProgressStatus.ARCHIVED;
      default: return ProgressStatus.UNSET;
    }
  }

  ItemType _parseItemType(String? type) {
    try {
      return ItemType.values.byName(type?.toUpperCase() ?? 'UNSET');
    } catch (_) {
      return ItemType.UNSET;
    }
  }

  Future<void> fetchItemById(int id) async {
    try {
      final map = await ApiService().getItemById(id);
      final item = Item(
        id: map['id'] as int,
        title: ItemTitle(value: map['title'] as String, editorSource: EditorSource(sourceType: SourceType.USER, name: "API")),
        priority: (map['priority'] as num?)?.toInt() ?? 0,
        progressStatus: _mapProgressStatus(map['progressStatus'] as String?),
        itemType: _parseItemType(map['itemType'] as String?),
      );
      
      int index = _items.indexWhere((item) => item.id == id);
      if (index != -1) {
        _items[index] = item;
      } else {
        _items.add(item);
      }
      notifyListeners();
    } catch (e) {
      print("Error fetching item by id: $e");
    }
  }

  Item? getItemById(int id) {
    try {
      return _items.firstWhere((item) => item.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> createItem(Item newItem) async {
    final Map<String, dynamic> data = {
      'title': newItem.title?.value,
      'priority': newItem.priority,
      'progressStatus': newItem.progressStatus.name,
      'itemType': newItem.itemType.name,
      'parentId': newItem.parentId,
    };

    try {
      await ApiService().postItem(data);
      _items.add(newItem);
      notifyListeners();
    } catch (e) {
      print("Error creating item on server: $e");
    }
  }

  void updateItem(Item newItem) {
    int index = _items.indexWhere((item) => item.id == newItem.id);
    if (index != -1) {
      _items[index] = newItem;
    } else {
      _items.add(newItem);
    }
    notifyListeners();

    final Map<String, dynamic> data = {
      'title': newItem.title?.value,
      'priority': newItem.priority,
      'progressStatus': newItem.progressStatus.name,
      'itemType': newItem.itemType.name,
      'parentId': newItem.parentId,
    };
    ApiService().updateItem(newItem.id, data).catchError((e) {
      print("Error updating item on server: $e");
    });
  }

  Future<void> deleteItem(int id) async {
    try {
      await ApiService().deleteItem(id);
      _items.removeWhere((item) => item.id == id);
      notifyListeners();
    } catch (e) {
      print("Error deleting item: $e");
    }
  }

  /// Updates a specific field of an item live.
  /// [id] is the unique identifier of the item.
  /// [fieldIdentifier] specifies which field to update (e.g., 'title', 'priority').
  /// [newValue] is the new value for that field.
  void updateFieldLive(int id, String fieldIdentifier, String newValue, bool pending, EditorSource editorSource) {
    print('Updating field "$fieldIdentifier" with value: "$newValue" for item ID: $id (pending=$pending)');
    final item = getItemById(id);
    if (item != null) {
      switch (fieldIdentifier) {
        case 'title':
          item.title = ItemTitle(value: newValue, editorSource: editorSource);
          break;
        case 'priority':
          item.priority = int.tryParse(newValue);
          break;
        case 'parentId':
          item.parentId = int.tryParse(newValue);
          break;
        default:
          break;
      }
      notifyListeners();

      final Map<String, dynamic> data = {};
      if (fieldIdentifier == 'title') {
        data['title'] = item.title?.value;
      } else if (fieldIdentifier == 'priority') {
        data['priority'] = item.priority;
      } else if (fieldIdentifier == 'parentId') {
        data['parentId'] = item.parentId;
      }

      if (data.isNotEmpty) {
        ApiService().updateItem(id, data).then((_) {
          dev.log('Successfully updated item $id on server');
        }).catchError((e) {
          dev.log('Failed to update item $id on server: $e');
        });
      }
    }
  }

}
