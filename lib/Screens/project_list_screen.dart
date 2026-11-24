import 'package:flutter/material.dart';
import '../data/project_repository.dart';
import '../models/project.dart';
import 'item_list_screen.dart';

class ProjectListScreen extends StatefulWidget {
  final Function(Project) onProjectSelected;

  const ProjectListScreen({
    super.key,
    required this.onProjectSelected,
  });

  @override
  State<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _ProjectListScreenState extends State<ProjectListScreen> {
  @override
  void initState() {
    super.initState();
    ProjectRepository.repository.fetchProjects();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ProjectRepository.repository,
      builder: (context, _) {
        final projects = ProjectRepository.repository.projects;

        if (projects.isEmpty) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.folder_special, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('No projects found.'),
                  const SizedBox(height: 8),
                  Text(
                    'Create a project to get started.',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Projects'),
            elevation: 0,
          ),
          body: ListView.builder(
            itemCount: projects.length,
            itemBuilder: (context, index) {
              final project = projects[index];
              return ListTile(
                leading: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: project.color ?? Colors.blue,
                    shape: BoxShape.circle,
                  ),
                ),
                title: Text(
                  project.name,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                onTap: () {
                  widget.onProjectSelected(project);
                },
              );
            },
          ),
        );
      },
    );
  }
}
