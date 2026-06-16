import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../shared/components.dart';

class BookingRequestView extends StatefulWidget {
  final UserModel tutor;

  const BookingRequestView({Key? key, required this.tutor}) : super(key: key);

  @override
  _BookingRequestViewState createState() => _BookingRequestViewState();
}

class _BookingRequestViewState extends State<BookingRequestView> {
  String? _selectedSubject;
  bool _isOnline = true;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 0);
  double _durationHours = 1.0;

  @override
  void initState() {
    super.initState();
    if (widget.tutor.subjects.isNotEmpty) {
      _selectedSubject = widget.tutor.subjects.first;
    }
  }

  void _submit() async {
    if (_selectedSubject == null) return;
    
    final student = Provider.of<AuthProvider>(context, listen: false).currentUser;
    final bookingProv = Provider.of<BookingProvider>(context, listen: false);

    if (student == null) return;

    DateTime sessionTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    try {
      await bookingProv.requestBooking(
        student: student,
        tutor: widget.tutor,
        subject: _selectedSubject!,
        dateTime: sessionTime,
        durationHours: _durationHours,
        isOnline: _isOnline,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking request sent successfully!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context); // Pop request screen
      Navigator.pop(context); // Pop details screen to return to dashboard
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Booking request failed: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(context) {
    final theme = Theme.of(context);
    final bookingProv = Provider.of<BookingProvider>(context);
    final totalCost = widget.tutor.hourlyRate * _durationHours;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule Session'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tutor details preview
            GlassCard(
              child: Row(
                children: [
                  UserAvatar(imageUrl: widget.tutor.avatarUrl, radius: 24, isVerified: widget.tutor.isVerified),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.tutor.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('\$${widget.tutor.hourlyRate.toStringAsFixed(0)}/hour', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Select Subject dropdown
            const Text('Choose Subject', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedSubject,
              items: widget.tutor.subjects
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedSubject = val),
              decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 16)),
            ),
            const SizedBox(height: 20),

            // Online vs Offline Mode Choice
            const Text('Class Format', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Online (Video Call)')),
                    selected: _isOnline,
                    onSelected: (val) => setState(() => _isOnline = true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('In-Person (Offline)')),
                    selected: !_isOnline,
                    onSelected: (val) => setState(() => _isOnline = false),
                  ),
                )
              ],
            ),
            const SizedBox(height: 20),

            // Date Picker Widget
            const Text('Select Date', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            InkWell(
              onTap: () async {
                DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                );
                if (picked != null) {
                  setState(() => _selectedDate = picked);
                }
              },
              child: GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(DateFormat('EEEE, MMM d, yyyy').format(_selectedDate)),
                    const Icon(Icons.calendar_month, color: Colors.grey),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Time Picker Widget
            const Text('Select Time', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            InkWell(
              onTap: () async {
                TimeOfDay? picked = await showTimePicker(
                  context: context,
                  initialTime: _selectedTime,
                );
                if (picked != null) {
                  setState(() => _selectedTime = picked);
                }
              },
              child: GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_selectedTime.format(context)),
                    const Icon(Icons.access_time, color: Colors.grey),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Duration Selection
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Duration', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('${_durationHours.toStringAsFixed(1)} Hours'),
              ],
            ),
            Slider(
              value: _durationHours,
              min: 0.5,
              max: 4.0,
              divisions: 7,
              label: '${_durationHours.toStringAsFixed(1)} Hours',
              onChanged: (val) => setState(() => _durationHours = val),
            ),
            const SizedBox(height: 24),

            // Summary card details
            GlassCard(
              gradient: LinearGradient(
                colors: [theme.colorScheme.primary.withOpacity(0.05), theme.colorScheme.primary.withOpacity(0.02)],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Payment Amount', style: TextStyle(fontWeight: FontWeight.w600)),
                  Text('\$${totalCost.toStringAsFixed(2)}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.black, color: theme.colorScheme.primary)),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Booking action button
            GradientButton(
              text: 'Confirm Booking Request',
              onPressed: _submit,
              isLoading: bookingProv.isLoading,
            )
          ],
        ),
      ),
    );
  }
}
