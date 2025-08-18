import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:login_signup/view_models/appointment_model.dart';
import 'package:login_signup/view_models/appointment_view_model.dart';
import 'package:login_signup/view_models/auth_view_model.dart';
import 'package:provider/provider.dart';

class AppointmentScreen extends StatefulWidget {
  const AppointmentScreen({super.key});

  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _dateController;
  DateTime? _selectedDate;
  bool _isEditing = false;
  String? _editingId;
  final DateFormat _dateFormatter = DateFormat('MMM dd, yyyy - hh:mm a');

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _dateController = TextEditingController();
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final appointmentViewModel = Provider.of<AppointmentViewModel>(context, listen: false);
    final userId = authViewModel.user?.id;
    if (userId != null) {
      await appointmentViewModel.loadAppointments(userId);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _selectDateTime(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(DateTime.now().year + 1),
    );
    
    if (date != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      
      if (time != null) {
        setState(() {
          _selectedDate = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
          _dateController.text = _dateFormatter.format(_selectedDate!);
        });
      }
    }
  }

  Future<void> _saveAppointment() async {
    if (_titleController.text.isEmpty || _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final appointmentViewModel = Provider.of<AppointmentViewModel>(context, listen: false);
    final userId = authViewModel.user?.id;

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not authenticated')),
      );
      return;
    }

    final appointment = Appointment(
      id: _editingId,
      userId: userId,
      title: _titleController.text,
      description: _descriptionController.text,
      dateTime: _selectedDate!,
      status: 'pending',
    );

    try {
      bool success;
      if (_isEditing) {
        success = await appointmentViewModel.updateAppointment(appointment);
      } else {
        success = await appointmentViewModel.createAppointment(appointment);
      }

      if (success && mounted) {
        _resetForm();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_isEditing ? 'Appointment updated!' : 'Appointment booked!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  void _editAppointment(Appointment appointment) {
    setState(() {
      _isEditing = true;
      _editingId = appointment.id;
      _titleController.text = appointment.title;
      _descriptionController.text = appointment.description;
      _selectedDate = appointment.dateTime;
      _dateController.text = _dateFormatter.format(appointment.dateTime);
    });
  }

  void _resetForm() {
    setState(() {
      _isEditing = false;
      _editingId = null;
      _titleController.clear();
      _descriptionController.clear();
      _dateController.clear();
      _selectedDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appointmentViewModel = Provider.of<AppointmentViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Appointments'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: _resetForm,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Appointment Form
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title *',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (Optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _dateController,
              decoration: const InputDecoration(
                labelText: 'Date & Time *',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
              readOnly: true,
              onTap: () => _selectDateTime(context),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: appointmentViewModel.isLoading ? null : _saveAppointment,
                child: appointmentViewModel.isLoading
                    ? const CircularProgressIndicator()
                    : Text(_isEditing ? 'Update Appointment' : 'Book Appointment'),
              ),
            ),
            const SizedBox(height: 5),
            const Divider(),
            const SizedBox(height: 16),
            // Appointments List
            Expanded(
              child: Consumer<AppointmentViewModel>(
                builder: (context, viewModel, child) {
                  if (viewModel.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  
                  if (viewModel.appointments.isEmpty) {
                    return const Center(child: Text('No appointments booked yet'));
                  }
                  
                  return ListView.builder(
                    itemCount: viewModel.appointments.length,
                    itemBuilder: (context, index) {
                      final appointment = viewModel.appointments[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(appointment.title),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_dateFormatter.format(appointment.dateTime)),
                              if (appointment.description.isNotEmpty)
                                Text(appointment.description),
                              Text('Status: ${appointment.status}'),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => _editAppointment(appointment),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _confirmDelete(appointment.id!),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(String appointmentId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this appointment?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    
    if (confirmed == true && mounted) {
      final appointmentViewModel = Provider.of<AppointmentViewModel>(context, listen: false);
      try {
        await appointmentViewModel.deleteAppointment(appointmentId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Appointment deleted')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete: ${e.toString()}')),
          );
        }
      }
    }
  }
}