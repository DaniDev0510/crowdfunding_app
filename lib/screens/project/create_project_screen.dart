import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../models/project_model.dart';
import '../../core/constants/app_colors.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/project_provider.dart';
import '../../widgets/animated_button.dart';

class CreateProjectScreen extends StatefulWidget {
  const CreateProjectScreen({super.key});

  @override
  State<CreateProjectScreen> createState() => _CreateProjectScreenState();
}

class _CreateProjectScreenState extends State<CreateProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final PageController _pageController = PageController();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _targetAmountController = TextEditingController();
  final _fundsUsageController = TextEditingController();
  final _roiController = TextEditingController();
  final _minInvestmentController = TextEditingController();
  final _teamSizeController = TextEditingController();
  final _risksController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  ProjectCategory? _selectedCategory;
  List<XFile> _selectedImages = [];
  List<XFile> _selectedDocuments = [];
  int _currentStep = 0;
  bool _isLoading = false;

  int _campaignDuration = 30;
  String _returnDuration = '1 an';
  String _projectStage = 'Idée';

  final List<Map<String, dynamic>> _categories = [
    {
      'value': ProjectCategory.agriculture,
      'label': 'Agriculture',
      'icon': Icons.agriculture
    },
    {
      'value': ProjectCategory.immobilier,
      'label': 'Immobilier',
      'icon': Icons.home
    },
    {
      'value': ProjectCategory.commerce,
      'label': 'Commerce',
      'icon': Icons.store
    },
    {
      'value': ProjectCategory.sante,
      'label': 'Santé',
      'icon': Icons.local_hospital
    },
    {
      'value': ProjectCategory.education,
      'label': 'Éducation',
      'icon': Icons.school
    },
    {
      'value': ProjectCategory.technologie,
      'label': 'Technologie',
      'icon': Icons.computer
    },
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _targetAmountController.dispose();
    _fundsUsageController.dispose();
    _roiController.dispose();
    _minInvestmentController.dispose();
    _teamSizeController.dispose();
    _risksController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() => _selectedImages = images.take(5).toList());
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  Future<void> _pickDocuments() async {
    try {
      final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
      if (file != null) {
        setState(() => _selectedDocuments.add(file));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  void _removeImage(int index) {
    setState(() => _selectedImages.removeAt(index));
  }

  void _removeDocument(int index) {
    setState(() => _selectedDocuments.removeAt(index));
  }

  void _nextStep() {
    if (_currentStep < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep++);
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep--);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Créer un Projet'),
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildProgressIndicator(),
          Expanded(
            child: Form(
              key: _formKey,
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildStep1(),
                  _buildStep2(),
                  _buildStep3(),
                ],
              ),
            ),
          ),
          _buildNavigationButtons(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: List.generate(3, (index) {
          final isActive = index <= _currentStep;
          return Expanded(
            child: Container(
              margin: EdgeInsets.only(right: index < 2 ? 8 : 0),
              height: 4,
              decoration: BoxDecoration(
                color: isActive ? AppColors.primary : Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStep1() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Étape 1/3: Informations de base',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        const Text('Photos du projet (max 5)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildImageSection(),
        const SizedBox(height: 24),
        const Text('Titre du projet *',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          controller: _titleController,
          decoration: InputDecoration(
            hintText: 'Ex: Restaurant à Yopougon',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          validator: (value) =>
              value == null || value.isEmpty ? 'Requis' : null,
        ),
        const SizedBox(height: 24),
        const Text('Catégorie *',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: _categories.map((cat) {
            final isSelected = _selectedCategory == cat['value'];
            return InkWell(
              onTap: () => setState(() => _selectedCategory = cat['value']),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(cat['icon'],
                        size: 20,
                        color: isSelected ? Colors.white : Colors.grey[700]),
                    const SizedBox(width: 8),
                    Text(cat['label'],
                        style: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey[700],
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        const Text('Description *',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          controller: _descriptionController,
          maxLines: 6,
          decoration: InputDecoration(
            hintText: 'Décrivez votre projet...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          validator: (value) {
            if (value == null || value.isEmpty) return 'Requis';
            if (value.length < 50) return 'Minimum 50 caractères';
            return null;
          },
        ),
        const SizedBox(height: 24),
        const Text('Montant à lever *',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          controller: _targetAmountController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            hintText: '1 000 000',
            suffixText: 'FCFA',
            prefixIcon: const Icon(Icons.attach_money),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          validator: (value) {
            if (value == null || value.isEmpty) return 'Requis';
            final amount = int.tryParse(value);
            if (amount == null || amount < 100000) return 'Min: 100,000 FCFA';
            return null;
          },
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildStep2() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Étape 2/3: Détails financiers',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        const Text('Utilisation des fonds *',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          controller: _fundsUsageController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Ex: 60% équipement, 30% stock, 10% marketing...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          validator: (value) =>
              value == null || value.isEmpty ? 'Requis' : null,
        ),
        const SizedBox(height: 24),
        const Text('ROI estimé (%) *',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          controller: _roiController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'Ex: 15',
            suffixText: '%',
            prefixIcon: const Icon(Icons.trending_up),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          validator: (value) =>
              value == null || value.isEmpty ? 'Requis' : null,
        ),
        const SizedBox(height: 24),
        const Text('Durée du retour *',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _returnDuration,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          items: ['6 mois', '1 an', '2 ans', '3 ans', '5 ans']
              .map((duration) =>
                  DropdownMenuItem(value: duration, child: Text(duration)))
              .toList(),
          onChanged: (value) => setState(() => _returnDuration = value!),
        ),
        const SizedBox(height: 24),
        const Text('Montant minimum d\'investissement *',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          controller: _minInvestmentController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            hintText: '50 000',
            suffixText: 'FCFA',
            prefixIcon: const Icon(Icons.money),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          validator: (value) {
            if (value == null || value.isEmpty) return 'Requis';
            final amount = int.tryParse(value);
            if (amount == null || amount < 10000) return 'Min: 10,000 FCFA';
            return null;
          },
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildStep3() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Étape 3/3: Informations complémentaires',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        const Text('Durée de la campagne *',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(
          children: [30, 60, 90].map((days) {
            final isSelected = _campaignDuration == days;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _campaignDuration = days),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$days jours',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey[700],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        const Text('Étape du projet *',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _projectStage,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          items: ['Idée', 'En cours', 'Opérationnel']
              .map(
                  (stage) => DropdownMenuItem(value: stage, child: Text(stage)))
              .toList(),
          onChanged: (value) => setState(() => _projectStage = value!),
        ),
        const SizedBox(height: 24),
        const Text('Taille de l\'équipe *',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          controller: _teamSizeController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            hintText: 'Nombre de personnes',
            prefixIcon: const Icon(Icons.people),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          validator: (value) =>
              value == null || value.isEmpty ? 'Requis' : null,
        ),
        const SizedBox(height: 24),
        const Text('Risques *',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          controller: _risksController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Quels sont les principaux risques ?',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          validator: (value) =>
              value == null || value.isEmpty ? 'Requis' : null,
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildImageSection() {
    return Column(
      children: [
        if (_selectedImages.isEmpty)
          GestureDetector(
            onTap: _pickImages,
            child: Container(
              height: 150,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate,
                      size: 48, color: Colors.grey[400]),
                  const SizedBox(height: 8),
                  Text('Ajouter des photos',
                      style: TextStyle(color: Colors.grey[600])),
                ],
              ),
            ),
          )
        else
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _selectedImages.length + 1,
              itemBuilder: (context, index) {
                if (index == _selectedImages.length &&
                    _selectedImages.length < 5) {
                  return GestureDetector(
                    onTap: _pickImages,
                    child: Container(
                      width: 100,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Icon(Icons.add, size: 32, color: Colors.grey[400]),
                    ),
                  );
                }
                if (index >= _selectedImages.length)
                  return const SizedBox.shrink();

                return Container(
                  width: 100,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: FileImage(File(_selectedImages[index].path)),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => _removeImage(index),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close,
                                color: Colors.white, size: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (_currentStep > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: _previousStep,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Précédent'),
                ),
              ),
            if (_currentStep > 0) const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: AnimatedButton(
                text: _currentStep < 2 ? 'Suivant' : 'Créer le projet',
                onPressed: _currentStep < 2 ? _nextStep : _submitProject,
                isLoading: _isLoading,
                icon:
                    _currentStep < 2 ? Icons.arrow_forward : Icons.check_circle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitProject() async {
    if (!_formKey.currentState!.validate() || _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Veuillez remplir tous les champs requis'),
            backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();
      final projectProvider = context.read<ProjectProvider>();

      if (authProvider.currentUser == null) {
        throw Exception('Vous devez être connecté');
      }

      List<String> imageUrls = [];
      if (_selectedImages.isNotEmpty) {
        imageUrls = [
          'https://via.placeholder.com/400x300.png?text=Image+1',
          'https://via.placeholder.com/400x300.png?text=Image+2',
          'https://via.placeholder.com/400x300.png?text=Image+3',
        ];

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mode démo: images placeholder utilisées'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
      }

      final project = ProjectModel(
        id: '',
        title: _titleController.text,
        description: _descriptionController.text,
        category: _selectedCategory!,
        targetAmount: double.parse(_targetAmountController.text),
        currentAmount: 0,
        creatorId: authProvider.currentUser!.id,
        imageUrls: imageUrls,
        status: ProjectStatus.active,
        endDate: DateTime.now().add(Duration(days: _campaignDuration)),
        createdAt: DateTime.now(),
        backersCount: 0,
        fundsUsage: _fundsUsageController.text.isNotEmpty
            ? _fundsUsageController.text
            : null,
        estimatedROI: double.tryParse(_roiController.text),
        returnDuration: _returnDuration,
        minInvestment: double.tryParse(_minInvestmentController.text),
        projectStage: _projectStage,
        teamSize: int.tryParse(_teamSizeController.text),
        risks: _risksController.text.isNotEmpty ? _risksController.text : null,
        documentUrls: [],
      );

      await projectProvider.createProject(project);

      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Projet créé avec succès ! 🎉'),
              backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}
