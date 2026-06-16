import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/payment_model.dart';
import '../../services/firestore_service.dart';
import '../shared/components.dart';

class EarningsView extends StatelessWidget {
  const EarningsView({Key? key}) : super(key: key);

  @override
  Widget build(context) {
    final theme = Theme.of(context);
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUser;
    final FirestoreService firestoreService = FirestoreService();

    if (user == null) {
      return const Center(child: Text('Not Authenticated'));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Earnings Dashboard'),
      ),
      body: StreamBuilder<List<PaymentModel>>(
        stream: firestoreService.streamPaymentsForTutor(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final payments = snapshot.data ?? [];
          
          double totalEarnings = 0.0;
          for (var p in payments) {
            if (p.status == 'success') {
              totalEarnings += p.amount;
            }
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Summary cards
              GlassCard(
                gradient: const LinearGradient(
                  colors: [Color(0xFF10B981), Color(0xFF047857)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('TOTAL EARNINGS', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(
                      '\$${totalEarnings.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.black, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Sessions: ${payments.length}', style: const TextStyle(color: Colors.white, fontSize: 13)),
                        const Text('Next payout: Weekly automatic', style: TextStyle(color: Colors.white70, fontSize: 11)),
                      ],
                    )
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Detail stat tiles
              Row(
                children: [
                  Expanded(
                    child: GlassCard(
                      child: const Column(
                        children: [
                          Text('Available Balance', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          SizedBox(height: 4),
                          Text('\$0.00', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlassCard(
                      child: const Column(
                        children: [
                          Text('Pending Payouts', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          SizedBox(height: 4),
                          Text('\$0.00', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 28),

              // Payment History Header
              Text('Transaction Logs', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              payments.isEmpty
                  ? GlassCard(
                      child: const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Text('No payouts recorded yet.'),
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: payments.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (ctx, idx) {
                        final payment = payments[idx];
                        return GlassCard(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Lesson Fee Received', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  Text(
                                    'Date: ${payment.timestamp.day}/${payment.timestamp.month}/${payment.timestamp.year}',
                                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                                  ),
                                ],
                              ),
                              Text(
                                '+\$${payment.amount.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              )
                            ],
                          ),
                        );
                      },
                    ),
            ],
          );
        },
      ),
    );
  }
}
