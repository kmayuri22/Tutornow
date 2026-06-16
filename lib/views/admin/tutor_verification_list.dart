import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../models/user_model.dart';
import '../shared/components.dart';

class TutorVerificationList extends StatelessWidget {
  const TutorVerificationList({Key? key}) : super(key: key);

  @override
  Widget build(context) {
    final theme = Theme.of(context);
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pending Approvals'),
      ),
      body: StreamBuilder<List<UserModel>>(
        stream: firestoreService.streamPendingTutors(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final pendingTutors = snapshot.data ?? [];

          if (pendingTutors.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 12),
                  const Text('All verification files reviewed!'),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: pendingTutors.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (ctx, idx) {
              final tutor = pendingTutors[idx];
              return GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        UserAvatar(imageUrl: tutor.avatarUrl, radius: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(tutor.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                              Text(tutor.email, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('Bio: ${tutor.bio.isNotEmpty ? tutor.bio : "No bio."}', style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 4),
                    Text('Subjects: ${tutor.subjects.join(', ')}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    
                    // Link to credentials file
                    InkWell(
                      onTap: () {
                        // Open simulated file download log/action
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Downloading file: ${tutor.verificationDocsUrl}')),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.attach_file, size: 16, color: Colors.blue),
                            SizedBox(width: 8),
                            Text('View Certificate PDF Document', style: TextStyle(fontSize: 12, color: Colors.blue, decoration: TextDecoration.underline)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              await firestoreService.verifyTutor(tutor.uid, false);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Tutor application rejected.'), backgroundColor: Colors.red),
                              );
                            },
                            style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red)),
                            child: const Text('Reject', style: TextStyle(color: Colors.red)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              await firestoreService.verifyTutor(tutor.uid, true);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Tutor verified successfully!'), backgroundColor: Colors.green),
                              );
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                            child: const Text('Approve', style: TextStyle(color: Colors.white)),
                          ),
                        )
                      ],
                    )
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
