import 'package:flutter/material.dart';
import '../models/project_model.dart';
import '../services/firestore_service.dart';

class ProjectProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<ProjectModel> _projects = [];
  List<ProjectModel> _filteredProjects = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ProjectModel> get projects =>
      _filteredProjects.isEmpty ? _projects : _filteredProjects;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Charger les projets depuis Firestore
  void loadProjects() {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getProjects().listen((projectList) {
      _projects = projectList;
      _filteredProjects = [];
      _isLoading = false;
      notifyListeners();
    }, onError: (error) {
      _errorMessage = error.toString();
      _isLoading = false;
      notifyListeners();
    });
  }

  // Rechercher des projets
  void searchProjects(String query) async {
    if (query.isEmpty) {
      _filteredProjects = [];
      notifyListeners();
      return;
    }

    _filteredProjects = _projects.where((project) {
      return project.title.toLowerCase().contains(query.toLowerCase()) ||
          project.description.toLowerCase().contains(query.toLowerCase());
    }).toList();

    notifyListeners();
  }

  // Filtrer par catégorie
  void filterByCategory(ProjectCategory? category) {
    if (category == null) {
      _filteredProjects = [];
    } else {
      _filteredProjects = _projects.where((project) {
        return project.category == category;
      }).toList();
    }
    notifyListeners();
  }

  // Créer un projet
  Future<String> createProject(ProjectModel project) async {
    try {
      _isLoading = true;
      notifyListeners();

      final projectId = await _firestoreService.createProject(project);

      _isLoading = false;
      notifyListeners();

      return projectId;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Investir dans un projet
  Future<void> investInProject({
    required String projectId,
    required String userId,
    required int amount,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestoreService.investInProject(
        projectId: projectId,
        userId: userId,
        amount: amount,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Récupérer les projets d'un créateur
  void loadCreatorProjects(String creatorId) {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getCreatorProjects(creatorId).listen((projectList) {
      _projects = projectList;
      _isLoading = false;
      notifyListeners();
    }, onError: (error) {
      _errorMessage = error.toString();
      _isLoading = false;
      notifyListeners();
    });
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
