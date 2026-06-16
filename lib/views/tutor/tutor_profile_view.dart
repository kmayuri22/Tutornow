import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../shared/components.dart';

class TutorProfileView extends StatefulWidget {
  const TutorProfileView({Key? key}) : super(key: key);

  @override
  _TutorProfileViewState createState() => _TutorProfileViewState();
}

class _TutorProfileViewState extends State<TutorProfileView> {
  final _firestoreService = FirestoreService();
  final _formKey = GlobalKey<FormState>();
  
  final _bioController = TextEditingController();
  final _subjectsController = TextEditingController();
  final _rateController = TextEditingController();
  final _experienceController = TextEditingController();

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user != null) {
      _bioController.text = user.bio;
      _subjectsController.text = user.subjects.join(', ');
      _rateController.text = user.hourlyRate.toStringAsFixed(0);
      _experienceController.text = user.experienceYears.toString();
    }
  }

  @override
  void dispose() {
    _bioController.dispose();
    _subjectsController.dispose();
    _rateController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  void _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final user = auth.currentUser!;

    List<String> subjects = _subjectsController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    UserModel updated = user.copyWith(
      bio: _bioController.text.trim(),
      subjects: subjects,
      hourlyRate: double.tryParse(_rateController.text) ?? user.hourlyRate,
      experienceYears: int.tryParse(_experienceController.text) ?? user.experienceYears,
    );

    try {
      await _firestoreService.updateUserProfile(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully!'), backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(context) {
    final theme = Theme.of(context);
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUser;

    if (user == null) {
      return const Center(child: Text('Not Authenticated'));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tutor Profile Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Avatar Info card
              GlassCard(
                child: Row(
                  children: [
                    UserAvatar(imageUrl: user.avatarUrl, radius: 28, isVerified: user.isVerified),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(user.email, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    )
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Inputs card
              GlassCard(
                child: Column(
                  children: [
                    CustomTextField(
                      controller: _bioController,
                      label: 'Biography',
                      hint: 'Tell students about your teaching style',
                      prefixIcon: Icons.article_outlined,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _subjectsController,
                      label: 'Subjects (comma-separated)',
                      hint: 'Mathematics, Physics, Chemistry',
                      prefixIcon: Icons.book_outlined,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: _rateController,
                            label: 'Hourly Rate (\$)',
                            hint: '45',
                            prefixIcon: Icons.monetization_on_outlined,
                            keyboardType: TextInputType.number,
                            validator: (val) => val == null || double.tryParse(val) == null ? 'Enter valid number' : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomTextField(
                            controller: _experienceController,
                            label: 'Experience (Years)',
                            hint: '5',
                            prefixIcon: Icons.work_history_outlined,
                            keyboardType: TextInputType.number,
                            validator: (val) => val == null || int.tryParse(val) == null ? 'Enter valid number' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    GradientButton(
                      text: 'Save Changes',
                      onPressed: _saveProfile,
                      isLoading: _isSaving,
                    )
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Logout Button
              OutlinedButton.icon(
                onPressed: () async {
                  await auth.signOut();
                },
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text('Sign Out', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  minimumSize: const Size(double.infinity, 50),
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
