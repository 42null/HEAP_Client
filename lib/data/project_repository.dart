import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import '../models/base_model.dart';
import '../models/item.dart';
import '../data/api_service.dart';

class ProjectRepository extends ChangeNotifier {
  static final ProjectRepository _instance = ProjectRepository._internal();
  factory ProjectRepository() => _instance;
  ProjectRepository._internal();

  static final ProjectRepository repository = ProjectRepository();

  final List<Item> _projects = [];

  List<Item> get projects => List.unmodifiable(_projects);

  Future<void> fetchProjects() async {
    try {
      final List<Map<String, dynamic>> maps = await ApiService().getProjects();
      _projects.clear();
      for (var map in maps) {
        _projects.add(Item(
          id: (map['id'] as num).toInt(),
          title: ItemTitle(
            value: (map['title'] as String?) ?? (map['name'] as String?) ?? 'Unnamed Project',
            editorSource: EditorSource(sourceType: SourceType.API, name: "API"),
          ),
          priority: 0,
          progressStatus: ProgressStatus.UNSET,
          itemType: ItemType.PROJECT,
        ));
      }
      notifyListeners();
    } catch (e) {
      dev.log("Error fetching projects: $e");
    }
  }

  void addProject(Item item) {
    _projects.add(item);
    notifyListeners();
  }

  void removeProject(int id) {
    _projects.removeWhere((p) => p.id == id);
    notifyListeners();
  }
}
