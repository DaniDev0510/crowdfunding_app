import 'package:flutter/material.dart';

// Animation de transition personnalisée
class SlidePageRoute extends PageRouteBuilder {
  final Widget page;

  SlidePageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeInOutCubic;

            var tween = Tween(begin: begin, end: end).chain(
              CurveTween(curve: curve),
            );

            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 300),
        );
}

// Animation fade
class FadePageRoute extends PageRouteBuilder {
  final Widget page;

  FadePageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 250),
        );
}

// Animation scale
class ScalePageRoute extends PageRouteBuilder {
  final Widget page;

  ScalePageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const curve = Curves.easeInOutBack;
            
            var scaleTween = Tween(begin: 0.8, end: 1.0).chain(
              CurveTween(curve: curve),
            );
            
            var fadeTween = Tween(begin: 0.0, end: 1.0);

            return ScaleTransition(
              scale: animation.drive(scaleTween),
              child: FadeTransition(
                opacity: animation.drive(fadeTween),
                child: child,
              ),
            );
          },
          transitionDuration: const Duration(milliseconds: 400),
        );
}

// Helper pour navigation animée
class AnimatedNavigator {
  static void push(BuildContext context, Widget page, {String type = 'slide'}) {
    PageRoute route;
    
    switch (type) {
      case 'fade':
        route = FadePageRoute(page: page);
        break;
      case 'scale':
        route = ScalePageRoute(page: page);
        break;
      default:
        route = SlidePageRoute(page: page);
    }
    
    Navigator.push(context, route);
  }
  
  static void pushReplacement(BuildContext context, Widget page, {String type = 'fade'}) {
    PageRoute route;
    
    switch (type) {
      case 'slide':
        route = SlidePageRoute(page: page);
        break;
      case 'scale':
        route = ScalePageRoute(page: page);
        break;
      default:
        route = FadePageRoute(page: page);
    }
    
    Navigator.pushReplacement(context, route);
  }
}
