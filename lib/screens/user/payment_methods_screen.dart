import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../../models/cart_item_model.dart';

class PaymentMethodsScreen extends ConsumerWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final methodsAsync = ref.watch(paymentMethodsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Payment Methods')),
      body: methodsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (methods) {
          if (methods.isEmpty) {
            return const Center(
              child: Text('No payment methods found. Please add a payment method.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey)),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: methods.length,
            itemBuilder: (_, i) {
              final m = methods[i];
              return Card(
                child: ListTile(
                  leading: _PaymentIcon(type: m.type),
                  title: Text(m.displayName),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.maskedNumber),
                      Text('Balance: \$${m.balance.toStringAsFixed(2)}',
                          style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                  isThreeLine: true,
                  trailing: TextButton(
                    onPressed: () => _showAddFundsDialog(context, ref, m),
                    child: const Text('Add Fund'),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        onPressed: () => _showAddMethodDialog(context, ref),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showAddFundsDialog(
      BuildContext context, WidgetRef ref, PaymentMethodModel method) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add Funds to ${method.displayName}'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
              labelText: 'Amount', prefixText: '\$'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final amount = double.tryParse(ctrl.text);
              if (amount == null || amount <= 0) return;
              await ref
                  .read(paymentServiceProvider)
                  .addFunds(method.id, amount);
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(
                        '\$${amount.toStringAsFixed(2)} added successfully!')));
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showAddMethodDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final numberCtrl = TextEditingController();
    final balanceCtrl = TextEditingController();
    String selectedType = 'mastercard';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Payment Method'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedType,
                decoration:
                    const InputDecoration(labelText: 'Select Payment System'),
                items: const [
                  DropdownMenuItem(
                      value: 'mastercard', child: Text('Mastercard')),
                  DropdownMenuItem(value: 'visa', child: Text('Visa')),
                  DropdownMenuItem(value: 'paypal', child: Text('PayPal')),
                ],
                onChanged: (v) => setState(() => selectedType = v!),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration:
                    const InputDecoration(hintText: 'Card Holder Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: numberCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Card Number'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: balanceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Balance'),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final user = ref.read(currentUserProvider);
                if (user == null) return;
                if (nameCtrl.text.isEmpty || numberCtrl.text.isEmpty) return;
                final balance =
                    double.tryParse(balanceCtrl.text) ?? 0;
                final method = PaymentMethodModel(
                  id: '',
                  userId: user.uid,
                  type: selectedType,
                  cardHolderName: nameCtrl.text.trim(),
                  cardNumber: numberCtrl.text.trim(),
                  balance: balance,
                );
                await ref
                    .read(paymentServiceProvider)
                    .addPaymentMethod(method);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Add Payment Method'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentIcon extends StatelessWidget {
  final String type;
  const _PaymentIcon({required this.type});

  @override
  Widget build(BuildContext context) {
    switch (type.toLowerCase()) {
      case 'mastercard':
        return CircleAvatar(
          backgroundColor: Colors.red.shade50,
          child: const Icon(Icons.credit_card, color: Colors.red),
        );
      case 'paypal':
        return CircleAvatar(
          backgroundColor: Colors.blue.shade50,
          child: const Icon(Icons.paypal, color: Colors.blue),
        );
      case 'visa':
        return CircleAvatar(
          backgroundColor: Colors.indigo.shade50,
          child: const Icon(Icons.credit_card, color: Colors.indigo),
        );
      default:
        return const CircleAvatar(child: Icon(Icons.payment));
    }
  }
}
