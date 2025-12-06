import 'package:flutter/material.dart';

class ProjectDetailsScreen extends StatelessWidget {
  final String projectId;
  
  const ProjectDetailsScreen({
    super.key,
    required this.projectId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du projet'),
      ),
      body: Center(
        child: Text('Projet ID: $projectId\n\nÉcran en cours de développement'),
      ),
    );
  }
}
