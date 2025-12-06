import 'package:flutter/material.dart';
import '../../screens/splash_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import 'package:crowdfunding_app/screens/home/home_screen.dart';
import '../../screens/project/project_list_screen.dart';
import '../../screens/project/create_project_screen.dart';
import '../../screens/profile/creator_dashboard.dart';
import '../../screens/home/project_detail_screen.dart';
import '../../screens/home/investment_screen.dart';
import '../../screens/home/investor_dashboard_screen.dart';
import '../../models/project_model.dart';
import '../../screens/notifications/notifications_screen.dart';
import 'package:crowdfunding_app/screens/profile/leprofile_screen.dart';
import '../../screens/home/modern_profile_screen.dart';
import '../../screens/favorites/favorites_screen.dart';
import '../../screens/search/search_screen.dart';
import '../../screens/main_navigation_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String projectList = '/projects';
  static const String projectDetails = '/project-details';
  static const String createProject = '/create-project';
  static const String investorDashboard = '/investor-dashboard';
  static const String creatorDashboard = '/creator-dashboard';
  static const String mainNavigation = '/navigation';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case '/profile':
        return MaterialPageRoute(builder: (_) => LeprofileScreen());

      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case '/notifications':
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());

      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());

      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) => const ModernHomeScreen());
      case mainNavigation:
        return MaterialPageRoute(builder: (_) => const MainNavigationScreen());
      case projectList:
        return MaterialPageRoute(builder: (_) => const ProjectListScreen());

      case '/project-detail':
      case projectDetails:
        final project = settings.arguments as ProjectModel;
        return MaterialPageRoute(
          builder: (context) => ProjectDetailScreen(project: project),
        );

      case '/investment':
        final project = settings.arguments as ProjectModel;
        return MaterialPageRoute(
          builder: (_) => InvestmentScreen(project: project),
        );

      case investorDashboard:
        return MaterialPageRoute(
            builder: (_) => const InvestorDashboardScreen());

      case creatorDashboard:
        return MaterialPageRoute(builder: (_) => const CreatorDashboard());

      case createProject:
        return MaterialPageRoute(builder: (_) => const CreateProjectScreen());

      case '/favorites':
        return MaterialPageRoute(builder: (_) => const FavoritesScreen());

      case '/search':
        return MaterialPageRoute(builder: (_) => const SearchScreen());

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('Route ${settings.name} non trouvée'),
            ),
          ),
        );
    }
  }
}
