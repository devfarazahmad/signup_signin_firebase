import 'package:flutter/material.dart';
import 'package:login_signup/appointments/appointment_screen.dart';
import 'package:login_signup/core/data/models/user_model.dart';
import 'package:login_signup/view_models/auth_view_model.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late TextEditingController _fullNameController;
  late TextEditingController _userNameController;
  late TextEditingController _bioController;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthViewModel>(context, listen: false).user;
    _fullNameController = TextEditingController(text: user?.fullName ?? '');
    _userNameController = TextEditingController(text: user?.userName ?? '');
    _bioController = TextEditingController(text: user?.bio ?? '');
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _userNameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _updateProfile() async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    
    try {
      final updatedUser = UserModel(
        id: authViewModel.user!.id,
        fullName: _fullNameController.text,
        userName: _userNameController.text,
        email: authViewModel.user!.email,
        bio: _bioController.text,
      );

      await authViewModel.updateProfile(
        fullName: _fullNameController.text,
        userName: _userNameController.text,
        bio: _bioController.text,
      );

      setState(() {
        _isEditing = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update profile: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = Provider.of<AuthViewModel>(context);
    final user = authViewModel.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                setState(() {
                  _isEditing = false;
                  _fullNameController.text = user?.fullName ?? '';
                  _userNameController.text = user?.userName ?? '';
                  _bioController.text = user?.bio ?? '';
                });
              },
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authViewModel.signOut();
            },
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (user != null) ...[
                if (!_isEditing) ...[
                  Text('Welcome, ${user.fullName}!', 
                      style: const TextStyle(fontSize: 24)),
                  const SizedBox(height: 16),
                  Text('Email: ${user.email}'),
                  const SizedBox(height: 16),
                  Text('Username: ${user.userName}'),
                  const SizedBox(height: 16),
                  Text('Bio: ${user.bio}'),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _isEditing = true;
                      });
                    },
                    child: const Text('Update Profile'),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AppointmentScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Book Appointment'),
                  ),
                ] else ...[
                  TextFormField(
                    controller: _fullNameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _userNameController,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _bioController,
                    decoration: const InputDecoration(
                      labelText: 'Bio',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _updateProfile,
                    child: const Text('Save Changes'),
                  ),
                ]
              ] else ...[
                const CircularProgressIndicator(),
                const SizedBox(height: 20),
                const Text('Loading user data...'),
              ],
            ],
          ),
        ),
      ),
    );
  }
}