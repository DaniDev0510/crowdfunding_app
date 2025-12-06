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
  final double targetAmount;
  final double currentAmount;
  final String creatorId;
  final List<String> imageUrls;
  final ProjectStatus status;
  final DateTime endDate;
  final DateTime createdAt;
  final int backersCount;

  // Nouveaux champs
  final String? fundsUsage; // Utilisation des fonds
  final double? estimatedROI; // ROI estimé (%)
  final String? returnDuration; // Durée du retour (ex: "1 an")
  final double? minInvestment; // Montant minimum d'investissement
  final String? projectStage; // Étape du projet (Idée, En cours, Opérationnel)
  final int? teamSize; // Taille de l'équipe
  final String? risks; // Risques
  final List<String>? documentUrls; // URLs des documents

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
    this.fundsUsage,
    this.estimatedROI,
    this.returnDuration,
    this.minInvestment,
    this.projectStage,
    this.teamSize,
    this.risks,
    this.documentUrls,
  });

  // Créer depuis Firestore
  factory ProjectModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return ProjectModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: _parseCategory(data['category']),
      targetAmount: (data['targetAmount'] ?? 0).toDouble(),
      currentAmount: (data['currentAmount'] ?? 0).toDouble(),
      creatorId: data['creatorId'] ?? '',
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      status: _parseStatus(data['status']),
      endDate: (data['endDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      backersCount: data['backersCount'] ?? 0,

      // Nouveaux champs
      fundsUsage: data['fundsUsage'],
      estimatedROI: data['estimatedROI']?.toDouble(),
      returnDuration: data['returnDuration'],
      minInvestment: data['minInvestment']?.toDouble(),
      projectStage: data['projectStage'],
      teamSize: data['teamSize'],
      risks: data['risks'],
      documentUrls: data['documentUrls'] != null
          ? List<String>.from(data['documentUrls'])
          : null,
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

      // Nouveaux champs
      if (fundsUsage != null) 'fundsUsage': fundsUsage,
      if (estimatedROI != null) 'estimatedROI': estimatedROI,
      if (returnDuration != null) 'returnDuration': returnDuration,
      if (minInvestment != null) 'minInvestment': minInvestment,
      if (projectStage != null) 'projectStage': projectStage,
      if (teamSize != null) 'teamSize': teamSize,
      if (risks != null) 'risks': risks,
      if (documentUrls != null) 'documentUrls': documentUrls,
    };
  }

  static ProjectCategory _parseCategory(dynamic value) {
    if (value == null) return ProjectCategory.autre;

    final str = value.toString().toLowerCase();

    if (str.contains('agriculture')) return ProjectCategory.agriculture;
    if (str.contains('immobilier')) return ProjectCategory.immobilier;
    if (str.contains('commerce')) return ProjectCategory.commerce;
    if (str.contains('sante') || str.contains('santé'))
      return ProjectCategory.sante;
    if (str.contains('education') || str.contains('éducation'))
      return ProjectCategory.education;
    if (str.contains('technologie')) return ProjectCategory.technologie;
    if (str.contains('tech')) return ProjectCategory.tech;
    if (str.contains('artisanat')) return ProjectCategory.artisanat;
    if (str.contains('energie') || str.contains('énergie'))
      return ProjectCategory.energie;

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

// Getters calculés
  double get fundingPercentage {
    if (targetAmount == 0) return 0;
    return (currentAmount / targetAmount * 100).clamp(0, 100);
  }

  int get daysLeft {
    final now = DateTime.now();
    if (endDate.isBefore(now)) return 0;
    return endDate.difference(now).inDays;
  }

  bool get isActive => status == ProjectStatus.active && daysLeft > 0;

  bool get isFunded => currentAmount >= targetAmount;
  // Méthode helper pour copier avec modifications
  ProjectModel copyWith({
    String? id,
    String? title,
    String? description,
    ProjectCategory? category,
    double? targetAmount,
    double? currentAmount,
    String? creatorId,
    List<String>? imageUrls,
    ProjectStatus? status,
    DateTime? endDate,
    DateTime? createdAt,
    int? backersCount,
    String? fundsUsage,
    double? estimatedROI,
    String? returnDuration,
    double? minInvestment,
    String? projectStage,
    int? teamSize,
    String? risks,
    List<String>? documentUrls,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      creatorId: creatorId ?? this.creatorId,
      imageUrls: imageUrls ?? this.imageUrls,
      status: status ?? this.status,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt ?? this.createdAt,
      backersCount: backersCount ?? this.backersCount,
      fundsUsage: fundsUsage ?? this.fundsUsage,
      estimatedROI: estimatedROI ?? this.estimatedROI,
      returnDuration: returnDuration ?? this.returnDuration,
      minInvestment: minInvestment ?? this.minInvestment,
      projectStage: projectStage ?? this.projectStage,
      teamSize: teamSize ?? this.teamSize,
      risks: risks ?? this.risks,
      documentUrls: documentUrls ?? this.documentUrls,
    );
  }
}
