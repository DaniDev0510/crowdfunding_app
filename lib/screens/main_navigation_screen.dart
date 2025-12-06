import 'package:flutter/material.dart';
import 'package:crowdfunding_app/screens/home/home_screen.dart';
import 'package:crowdfunding_app/screens/search/search_screen.dart';
import 'package:crowdfunding_app/screens/profile/leprofile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  // ✅ Clés de navigation pour chaque onglet
  final List<GlobalKey<NavigatorState>> _navigatorKeys = [
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
  ];

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Gérer le retour arrière pour chaque onglet
        final isFirstRouteInCurrentTab =
            !await _navigatorKeys[_currentIndex].currentState!.maybePop();

        if (isFirstRouteInCurrentTab) {
          // Si on est déjà sur la première route de l'onglet
          if (_currentIndex != 0) {
            // Retourner à l'onglet Accueil
            setState(() => _currentIndex = 0);
            return false;
          }
        }
        return isFirstRouteInCurrentTab;
      },
      child: Scaffold(
        body: Stack(
          children: List.generate(
            4,
            (index) => Offstage(
              offstage: _currentIndex != index,
              child: _buildNavigator(index),
            ),
          ),
        ),
        bottomNavigationBar: _buildBottomNavBar(),
      ),
    );
  }

  // ✅ Construire un Navigator pour chaque onglet
  Widget _buildNavigator(int index) {
    return Navigator(
      key: _navigatorKeys[index],
      onGenerateRoute: (routeSettings) {
        return MaterialPageRoute(
          builder: (context) => _getPage(index),
        );
      },
    );
  }

  // ✅ Obtenir la page selon l'index
  Widget _getPage(int index) {
    switch (index) {
      case 0:
        return const ModernHomeScreen(showBottomNav: false);
      case 1:
        return const SearchScreen();
      case 2:
        return const Center(child: Text('Ajouter'));
      case 3:
        return const LeprofileScreen();
      default:
        return const ModernHomeScreen(showBottomNav: false);
    }
  }

  Widget _buildBottomNavBar() {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(icon: Icons.home_rounded, label: 'Accueil', index: 0),
          _buildNavItem(
              icon: Icons.search_rounded, label: 'Rechercher', index: 1),
          _buildNavItem(
              icon: Icons.add_circle_rounded, label: 'Ajouter', index: 2),
          _buildNavItem(icon: Icons.person_rounded, label: 'Profil', index: 3),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isActive = _currentIndex == index;
    final itemColor = isActive ? const Color(0xFF5B6CF2) : Colors.grey;

    return InkWell(
      onTap: () {
        if (index == 2) {
          // Pour l'onglet "Ajouter", ouvrir une page modale ou fullscreen
          Navigator.pushNamed(context, '/create-project');
        } else {
          setState(() => _currentIndex = index);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: itemColor, size: 26),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: itemColor,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
