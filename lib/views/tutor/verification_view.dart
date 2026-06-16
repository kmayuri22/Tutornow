import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../shared/components.dart';

class VerificationView extends StatefulWidget {
  const VerificationView({Key? key}) : super(key: key);

  @override
  _VerificationViewState createState() => _VerificationViewState();
}

class _VerificationViewState extends State<VerificationView> {
  final _titleController = TextEditingController();
  bool _isUploading = false;
  String _mockDocumentUrl = '';

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _uploadDocument() async {
    if (_titleController.text.trim().isEmpty) return;

    setState(() => _isUploading = true);
    final auth = Provider.of<AuthProvider>(context, listen: false);

    // Simulate network latency for file upload to Firebase Storage
    await Future.delayed(const Duration(seconds: 2));

    // Mock document URL returned by Firebase Storage
    String uploadedUrl = 'https://firebasestorage.googleapis.com/v0/b/tutornow-mock/o/docs%2F${_titleController.text.replaceAll(' ', '_')}.pdf?alt=media';

    try {
      await auth.uploadVerificationDocs(uploadedUrl);
      setState(() {
        _mockDocumentUrl = uploadedUrl;
        _isUploading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Qualification documents uploaded! Admin has been notified.'), backgroundColor: Colors.green),
      );
    } catch (e) {
      setState(() => _isUploading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(context) {
    final theme = Theme.of(context);
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tutor Verification'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Get Verified',
              style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'To keep our community safe and high-quality, all tutors must submit qualifications before offering lessons.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),

            // Status Card
            GlassCard(
              gradient: LinearGradient(
                colors: user.isVerified 
                    ? [Colors.green.withOpacity(0.1), Colors.green.withOpacity(0.05)]
                    : [Colors.orange.withOpacity(0.1), Colors.orange.withOpacity(0.05)],
              ),
              child: Row(
                children: [
                  Icon(
                    user.isVerified ? Icons.verified : Icons.hourglass_empty,
                    color: user.isVerified ? Colors.green : Colors.orange,
                    size: 32,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.isVerified ? 'Verified Account' : 'Verification Status',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: user.isVerified ? Colors.green : Colors.orange,
                          ),
                        ),
                        Text(
                          user.isVerified 
                              ? 'Your profile is active and visible in student searches.'
                              : user.verificationDocsUrl.isNotEmpty 
                                  ? 'Documents submitted. Review is underway.'
                                  : 'No documents submitted yet.',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Form to Upload (only if unverified)
            if (!user.isVerified && user.verificationDocsUrl.isEmpty) ...[
              Text('Submit Qualifications', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              GlassCard(
                child: Column(
                  children: [
                    CustomTextField(
                      controller: _titleController,
                      label: 'Qualification Title',
                      hint: 'e.g. B.Sc. Mathematics, Stanford',
                      prefixIcon: Icons.card_membership,
                    ),
                    const SizedBox(height: 20),
                    InkWell(
                      onTap: _isUploading ? null : _uploadDocument,
                      child: Container(
                        height: 120,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.withOpacity(0.4), style: BorderStyle.solid),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: _isUploading
                              ? const CircularProgressIndicator()
                              : const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.cloud_upload_outlined, size: 36, color: Colors.indigo),
                                    SizedBox(height: 8),
                                    Text('Tap to simulate certificate upload (.pdf)', style: TextStyle(fontSize: 12, color: Colors.indigo)),
                                  ],
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    GradientButton(
                      text: 'Submit to Admin',
                      onPressed: _uploadDocument,
                      isLoading: _isUploading,
                    )
                  ],
                ),
              ),
            ],
            
            if (user.verificationDocsUrl.isNotEmpty && !user.isVerified) ...[
              const SizedBox(height: 24),
              GlassCard(
                child: const Column(
                  children: [
                    Icon(Icons.mark_email_read_outlined, color: Colors.grey, size: 48),
                    SizedBox(height: 12),
                    Text(
                      'Submission Received',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Admin review takes 24-48 hours. We will email you once verification status changes.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              )
            ]
          ],
        ),
      ),
    );
  }
}
