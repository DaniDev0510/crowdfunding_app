import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/project_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _projectsCollection =>
      _firestore.collection('projects');

  Stream<List<ProjectModel>> getProjects() {
    return _projectsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) {
            final data = doc.data();
            if (data is Map<String, dynamic>) {
              return ProjectModel.fromFirestore(doc);
            }
          })
          .whereType<ProjectModel>()
          .toList();
    });
  }

  Future<ProjectModel?> getProjectById(String id) async {
    try {
      final doc = await _projectsCollection.doc(id).get();
      if (!doc.exists) return null;

      return ProjectModel.fromFirestore(doc);
    } catch (e) {
      return null;
    }
  }

  Future<String> createProject(ProjectModel project) async {
    try {
      final docRef = await _projectsCollection.add({
        'title': project.title,
        'description': project.description,
        'category': project.category.toString(),
        'targetAmount': project.targetAmount,
        'currentAmount': project.currentAmount,
        'creatorId': project.creatorId,
        'imageUrls': project.imageUrls,
        'status': project.status.toString(),
        'endDate': Timestamp.fromDate(project.endDate),
        'createdAt': Timestamp.fromDate(project.createdAt),
        'backersCount': project.backersCount,
        // NOUVEAUX CHAMPS
        if (project.fundsUsage != null) 'fundsUsage': project.fundsUsage,
        if (project.estimatedROI != null) 'estimatedROI': project.estimatedROI,
        if (project.returnDuration != null)
          'returnDuration': project.returnDuration,
        if (project.minInvestment != null)
          'minInvestment': project.minInvestment,
        if (project.projectStage != null) 'projectStage': project.projectStage,
        if (project.teamSize != null) 'teamSize': project.teamSize,
        if (project.risks != null) 'risks': project.risks,
        if (project.documentUrls != null) 'documentUrls': project.documentUrls,
      });

      return docRef.id;
    } catch (e) {
      throw Exception('Erreur lors de la création du projet: $e');
    }
  }

  Future<void> updateProject(
      String projectId, Map<String, dynamic> updates) async {
    try {
      await _projectsCollection.doc(projectId).update(updates);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour: $e');
    }
  }

  Future<void> investInProject({
    required String projectId,
    required String userId,
    required int amount,
  }) async {
    try {
      await _firestore.runTransaction((transaction) async {
        final projectDoc =
            await transaction.get(_projectsCollection.doc(projectId));

        if (!projectDoc.exists) {
          throw Exception('Projet non trouvé');
        }

        final data = projectDoc.data();
        if (data is! Map<String, dynamic>) {
          throw Exception('Données invalides');
        }

        final currentAmount = (data['currentAmount'] as num?)?.toInt() ?? 0;
        final backersCount = (data['backersCount'] as num?)?.toInt() ?? 0;

        transaction.update(_projectsCollection.doc(projectId), {
          'currentAmount': currentAmount + amount,
          'backersCount': backersCount + 1,
        });

        final investmentRef = _firestore.collection('investments').doc();
        transaction.set(investmentRef, {
          'projectId': projectId,
          'userId': userId,
          'amount': amount,
          'createdAt': FieldValue.serverTimestamp(),
          'status': 'completed',
        });
      });
    } catch (e) {
      throw Exception('Erreur lors de l\'investissement: $e');
    }
  }

  Stream<List<Map<String, dynamic>>> getUserInvestments(String userId) {
    return _firestore
        .collection('investments')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  Stream<List<ProjectModel>> getCreatorProjects(String creatorId) {
    return _projectsCollection
        .where('creatorId', isEqualTo: creatorId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ProjectModel.fromFirestore(doc))
          .toList();
    });
  }

  Future<List<ProjectModel>> searchProjects(String query) async {
    try {
      final snapshot = await _projectsCollection
          .where('title', isGreaterThanOrEqualTo: query)
          .where('title', isLessThanOrEqualTo: '$query\uf8ff')
          .get();

      return snapshot.docs
          .map((doc) => ProjectModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Erreur lors de la recherche : $e');
      return [];
    }
  }

  Stream<List<ProjectModel>> getProjectsByCategory(ProjectCategory category) {
    return _projectsCollection
        .where('category', isEqualTo: category.toString())
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ProjectModel.fromFirestore(doc))
          .toList();
    });
  }
}
