import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/project_model.dart';
import '../models/investment_model.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== PROJETS ====================

  // Créer un projet
  Future<String> createProject(ProjectModel project) async {
    try {
      final docRef = await _firestore
          .collection('projects')
          .add(project.toFirestore());
      
      return docRef.id;
    } catch (e) {
      throw Exception('Erreur lors de la création du projet: ${e.toString()}');
    }
  }

  // Obtenir tous les projets approuvés et actifs
  Stream<List<ProjectModel>> getActiveProjects() {
    return _firestore
        .collection('projects')
        .where('isApproved', isEqualTo: true)
        .where('status', isEqualTo: 'active')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ProjectModel.fromFirestore(doc))
          .toList();
    });
  }

  // Obtenir les projets par catégorie
  Stream<List<ProjectModel>> getProjectsByCategory(ProjectCategory category) {
    return _firestore
        .collection('projects')
        .where('category', isEqualTo: category.toString().split('.').last)
        .where('isApproved', isEqualTo: true)
        .where('status', isEqualTo: 'active')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ProjectModel.fromFirestore(doc))
          .toList();
    });
  }

  // Obtenir un projet spécifique
  Future<ProjectModel?> getProject(String projectId) async {
    try {
      final doc = await _firestore
          .collection('projects')
          .doc(projectId)
          .get();

      if (!doc.exists) return null;

      return ProjectModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Erreur lors de la récupération du projet');
    }
  }

  // Obtenir les projets d'un créateur
  Stream<List<ProjectModel>> getCreatorProjects(String creatorId) {
    return _firestore
        .collection('projects')
        .where('creatorId', isEqualTo: creatorId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ProjectModel.fromFirestore(doc))
          .toList();
    });
  }

  // Mettre à jour un projet
  Future<void> updateProject(String projectId, Map<String, dynamic> updates) async {
    try {
      await _firestore
          .collection('projects')
          .doc(projectId)
          .update(updates);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du projet');
    }
  }

  // Rechercher des projets
  Future<List<ProjectModel>> searchProjects(String query) async {
    try {
      // Recherche simple par titre (Firestore n'a pas de recherche full-text native)
      final snapshot = await _firestore
          .collection('projects')
          .where('isApproved', isEqualTo: true)
          .where('status', isEqualTo: 'active')
          .get();

      final projects = snapshot.docs
          .map((doc) => ProjectModel.fromFirestore(doc))
          .where((project) => 
              project.title.toLowerCase().contains(query.toLowerCase()) ||
              project.description.toLowerCase().contains(query.toLowerCase()))
          .toList();

      return projects;
    } catch (e) {
      throw Exception('Erreur lors de la recherche');
    }
  }

  // ==================== INVESTISSEMENTS ====================

  // Créer un investissement
  Future<String> createInvestment(InvestmentModel investment) async {
    try {
      // Ajouter l'investissement
      final docRef = await _firestore
          .collection('investments')
          .add(investment.toFirestore());

      // Mettre à jour le montant du projet et le nombre de contributeurs
      await _updateProjectFunding(
        investment.projectId,
        investment.amount,
      );

      return docRef.id;
    } catch (e) {
      throw Exception('Erreur lors de la création de l\'investissement: ${e.toString()}');
    }
  }

  // Mettre à jour le financement du projet
  Future<void> _updateProjectFunding(String projectId, double amount) async {
    try {
      final projectRef = _firestore.collection('projects').doc(projectId);
      
      await _firestore.runTransaction((transaction) async {
        final projectDoc = await transaction.get(projectRef);
        
        if (!projectDoc.exists) {
          throw Exception('Projet introuvable');
        }

        final currentAmount = (projectDoc.data()!['currentAmount'] ?? 0).toDouble();
        final backersCount = (projectDoc.data()!['backersCount'] ?? 0);

        transaction.update(projectRef, {
          'currentAmount': currentAmount + amount,
          'backersCount': backersCount + 1,
        });
      });
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du financement');
    }
  }

  // Obtenir les investissements d'un utilisateur
  Stream<List<InvestmentModel>> getUserInvestments(String userId) {
    return _firestore
        .collection('investments')
        .where('investorId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => InvestmentModel.fromFirestore(doc))
          .toList();
    });
  }

  // Obtenir les investissements d'un projet
  Stream<List<InvestmentModel>> getProjectInvestments(String projectId) {
    return _firestore
        .collection('investments')
        .where('projectId', isEqualTo: projectId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => InvestmentModel.fromFirestore(doc))
          .toList();
    });
  }

  // Mettre à jour le statut d'un investissement
  Future<void> updateInvestmentStatus({
    required String investmentId,
    required InvestmentStatus status,
    String? transactionId,
  }) async {
    try {
      final Map<String, dynamic> updates = {
        'status': status.toString().split('.').last,
      };

      if (status == InvestmentStatus.completed) {
        updates['completedAt'] = Timestamp.now();
      }

      if (transactionId != null) {
        updates['transactionId'] = transactionId;
      }

      await _firestore
          .collection('investments')
          .doc(investmentId)
          .update(updates);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour de l\'investissement');
    }
  }

  // ==================== STATISTIQUES ====================

  // Obtenir le total investi par un utilisateur
  Future<double> getTotalInvested(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('investments')
          .where('investorId', isEqualTo: userId)
          .where('status', isEqualTo: 'completed')
          .get();

      double total = 0;
      for (var doc in snapshot.docs) {
        total += (doc.data()['amount'] ?? 0).toDouble();
      }

      return total;
    } catch (e) {
      return 0;
    }
  }

  // Obtenir le nombre de projets financés par un utilisateur
  Future<int> getProjectsBackedCount(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('investments')
          .where('investorId', isEqualTo: userId)
          .where('status', isEqualTo: 'completed')
          .get();

      // Compter les projets uniques
      final projectIds = snapshot.docs
          .map((doc) => doc.data()['projectId'])
          .toSet();

      return projectIds.length;
    } catch (e) {
      return 0;
    }
  }
}
