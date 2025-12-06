import 'package:cloud_firestore/cloud_firestore.dart';

enum ProjectCategory {
  agriculture,
  immobilier,
  commerce,
  sante,
  education,
  technologie,
  tech,
  artisanat,
  energie,
  autre,
}

enum ProjectStatus { draft, active, funded, completed, cancelled }

class ProjectModel {
  final String id;
  final String title;
  final String description;
  final ProjectCategory category;
  final int targetAmount;
  final int currentAmount;
  final String creatorId;
  final List<String> imageUrls;
  final ProjectStatus status;
  final DateTime endDate;
  final DateTime createdAt;
  final int backersCount;

  ProjectModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.targetAmount,
    required this.currentAmount,
    required this.creatorId,
    required this.imageUrls,
    required this.status,
    required this.endDate,
    required this.createdAt,
    required this.backersCount,
  });

  // Créer depuis Firestore
  factory ProjectModel.fromFirestore(Map<String, dynamic> data, String id) {
    return ProjectModel(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: _parseCategory(data['category']),
      targetAmount: data['targetAmount'] ?? 0,
      currentAmount: data['currentAmount'] ?? 0,
      creatorId: data['creatorId'] ?? '',
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      status: _parseStatus(data['status']),
      endDate: (data['endDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      backersCount: data['backersCount'] ?? 0,
    );
  }

  // Convertir en Map pour Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'category': category.toString(),
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'creatorId': creatorId,
      'imageUrls': imageUrls,
      'status': status.toString(),
      'endDate': Timestamp.fromDate(endDate),
      'createdAt': Timestamp.fromDate(createdAt),
      'backersCount': backersCount,
    };
  }

  static ProjectCategory _parseCategory(dynamic value) {
    if (value == null) return ProjectCategory.autre;
    
    final str = value.toString().toLowerCase();
    
    if (str.contains('agriculture')) return ProjectCategory.agriculture;
    if (str.contains('immobilier')) return ProjectCategory.immobilier;
    if (str.contains('commerce')) return ProjectCategory.commerce;
    if (str.contains('sante') || str.contains('santé')) return ProjectCategory.sante;
    if (str.contains('education') || str.contains('éducation')) return ProjectCategory.education;
    if (str.contains('technologie')) return ProjectCategory.technologie;
    if (str.contains('tech')) return ProjectCategory.tech;
    if (str.contains('artisanat')) return ProjectCategory.artisanat;
    if (str.contains('energie') || str.contains('énergie')) return ProjectCategory.energie;
    
    return ProjectCategory.autre;
  }

  static ProjectStatus _parseStatus(dynamic value) {
    if (value == null) return ProjectStatus.active;
    
    final str = value.toString().toLowerCase();
    
    if (str.contains('draft')) return ProjectStatus.draft;
    if (str.contains('active')) return ProjectStatus.active;
    if (str.contains('funded')) return ProjectStatus.funded;
    if (str.contains('completed')) return ProjectStatus.completed;
    if (str.contains('cancelled')) return ProjectStatus.cancelled;
    
    return ProjectStatus.active;
  }
}
