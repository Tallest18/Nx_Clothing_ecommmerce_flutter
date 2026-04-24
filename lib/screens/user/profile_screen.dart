import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../auth/login_screen.dart';
import 'orders_screen.dart';
import 'payment_methods_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 32),
            // Avatar
            CircleAvatar(
              radius: 48,
              backgroundColor: Colors.purple.shade100,
              child: const Icon(Icons.person, size: 48, color: Colors.purple),
            ),
            const SizedBox(height: 12),
            Text(
              user?.name ?? 'User',
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              user?.email ?? '',
              style: TextStyle(color: Colors.grey.shade500),
            ),
            const SizedBox(height: 32),
            const Divider(height: 1),
            _ProfileTile(
              icon: Icons.receipt_outlined,
              label: 'Order',
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const OrdersScreen())),
            ),
            _ProfileTile(
              icon: Icons.credit_card_outlined,
              label: 'Payment Method',
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const PaymentMethodsScreen())),
            ),
            _ProfileTile(
              icon: Icons.info_outline,
              label: 'About Us',
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'NX Shop',
                applicationVersion: '1.0.0',
                children: const [
                  Text(
                      'A complete Flutter e-commerce app built with Firebase & Riverpod.'),
                ],
              ),
            ),
            _ProfileTile(
              icon: Icons.logout,
              label: 'Log Out',
              onTap: () async {
                await ref.read(authServiceProvider).signOut();
                ref.read(currentUserProvider.notifier).state = null;
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (_) => false,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ProfileTile(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: Colors.black87),
          title: Text(label),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
        const Divider(height: 1, indent: 16),
      ],
    );
  }
}
