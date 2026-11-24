import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import '../models/base_model.dart';
import '../models/project.dart';
import '../data/api_service.dart';

class ProjectRepository extends ChangeNotifier {
  static final ProjectRepository _instance = ProjectRepository._internal();
  factory ProjectRepository() => _instance;
  ProjectRepository._internal();

  static final ProjectRepository repository = ProjectRepository();

  final List<Project> _projects = [];

  List<Project> get projects => List.unmodifiable(_projects);

  Future<void> fetchProjects() async {
    try {
      final List<Map<String, dynamic>> maps = await ApiService().getProjects();
      _projects.clear();
      for (var map in maps) {
        _projects.add(Project(
          id: (map['id'] as num).toInt(),
          name: (map['title'] as String?) ?? (map['name'] as String?) ?? 'Unnamed Project',
          color: map['color'] != null ? Color(int.parse((map['color'] as String).replaceFirst('#', '0xFF'))) : null,
        ));
      }
      notifyListeners();
    } catch (e) {
      dev.log("Error fetching projects: $e");
    }
  }

  void addProject(Project project) {
    _projects.add(project);
    notifyListeners();
  }

  void removeProject(int id) {
    _projects.removeWhere((p) => p.id == id);
    notifyListeners();
  }
}
