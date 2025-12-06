import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = [
      {'title': 'Nouveau projet', 'message': 'Un nouveau projet immobilier disponible', 'time': '5 min', 'isRead': false, 'icon': Icons.new_releases, 'color': Colors.blue},
      {'title': 'Investissement confirmé', 'message': 'Votre investissement de 50,000 FCFA confirmé', 'time': '1h', 'isRead': false, 'icon': Icons.check_circle, 'color': Colors.green},
      {'title': 'Retour reçu', 'message': 'Vous avez reçu 5,000 FCFA', 'time': '3h', 'isRead': true, 'icon': Icons.account_balance_wallet, 'color': Colors.orange},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Toutes les notifications marquées comme lues')),
              );
            },
            child: const Text('Tout lire'),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notif = notifications[index];
          return _buildNotificationCard(
            context,
            notif['title'] as String,
            notif['message'] as String,
            notif['time'] as String,
            notif['isRead'] as bool,
            notif['icon'] as IconData,
            notif['color'] as Color,
          );
        },
      ),
    );
  }

  Widget _buildNotificationCard(BuildContext context, String title, String message, String time, bool isRead, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isRead ? Colors.white : AppColors.primary.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 15, fontWeight: isRead ? FontWeight.w600 : FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(message, style: TextStyle(fontSize: 13, color: Colors.grey[700]), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 8),
                    Text('Il y a $time', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                  ],
                ),
              ),
              if (!isRead) Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
            ],
          ),
        ),
      ),
    );
  }
}
