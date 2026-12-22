import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:storage_client/storage_client.dart';
import '../config.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Discover users and public posts — coming soon'),
    );
  }
}

class ReelsScreen extends StatelessWidget {
  const ReelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Lifebook Reels — coming soon'));
  }
}

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Private messages — coming soon'));
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Notifications — coming soon')),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _bioController = TextEditingController();

  final _picker = ImagePicker();

  bool _loading = true;
  bool _saving = false;
  bool _uploading = false;

  String? _avatarUrl;
  Uint8List? _imageBytes;
  String? _error;
  String? _message;

  String get _userId => supabase.auth.currentUser!.id;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Please log in again.');
      }

      final data = await supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single();

      if (!mounted) return;

      _nameController.text = data['display_name'] ?? '';
      _usernameController.text = data['username'] ?? '';
      _bioController.text = data['bio'] ?? '';
      _avatarUrl = data['avatar_url'];

      setState(() {
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = 'Unable to load profile: $e';
      });
    }
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (file == null) return;

      final bytes = await file.readAsBytes();

      if (!mounted) return;

      setState(() {
        _imageBytes = bytes;
        _message = null;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Unable to select photo: $e');
    }
  }

  Future<void> _uploadPhoto() async {
    if (_imageBytes == null) return;

    setState(() {
      _uploading = true;
      _error = null;
      _message = null;
    });

    try {
      final path = '$_userId/profile_${DateTime.now().millisecondsSinceEpoch}.jpg';

      await supabase.storage
          .from('profile-photos')
          .uploadBinary(
            path,
            _imageBytes!,
            fileOptions: FileOptions(
              contentType: 'image/jpeg',
              upsert: false,
            ),
          );

      final url = supabase.storage
          .from('profile-photos')
          .getPublicUrl(path);

      await supabase
          .from('profiles')
          .update({'avatar_url': url})
          .eq('id', _userId);

      if (!mounted) return;

      setState(() {
        _avatarUrl = url;
        _imageBytes = null;
        _message = 'Profile photo updated successfully.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Photo upload failed: $e');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    final username = _usernameController.text.trim().toLowerCase();
    final bio = _bioController.text.trim();

    if (name.isEmpty) {
      setState(() => _error = 'Please enter your display name.');
      return;
    }

    if (username.isEmpty ||
        !RegExp(r'^[a-z0-9_]{3,20}$').hasMatch(username)) {
      setState(() => _error =
          'Username must be 3–20 characters using letters, numbers or underscores.');
      return;
    }

    if (bio.length > 300) {
      setState(() => _error = 'Biography cannot exceed 300 characters.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
      _message = null;
    });

    try {
      await supabase.from('profiles').update({
        'display_name': name,
        'username': username,
        'bio': bio,
      }).eq('id', _userId);

      if (!mounted) return;

      setState(() {
        _message = 'Your profile has been saved successfully.';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString().contains('23505')
            ? 'That username is already taken. Choose another.'
            : 'Could not save profile: $e';
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _signOut() async {
    await supabase.auth.signOut();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _nameController.text.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  setState(() {
                    _loading = true;
                    _error = null;
                  });
                  _loadProfile();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'My Profile',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),

          Center(
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 58,
                  backgroundColor: Colors.green.shade100,
                  backgroundImage: _imageBytes != null
                      ? MemoryImage(_imageBytes!) as ImageProvider<Object>
                      : _avatarUrl != null
                          ? NetworkImage(_avatarUrl!) as ImageProvider<Object>
                          : null,
                  child: _imageBytes == null && _avatarUrl == null
                      ? const Icon(Icons.person, size: 60)
                      : null,
                ),
                IconButton.filled(
                  onPressed: _uploading ? null : _pickPhoto,
                  icon: const Icon(Icons.camera_alt),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),
          const Text(
            'Tap the camera to choose a profile photo.',
            textAlign: TextAlign.center,
          ),

          if (_imageBytes != null) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _uploading ? null : _uploadPhoto,
              icon: const Icon(Icons.cloud_upload),
              label: Text(_uploading ? 'Uploading...' : 'Upload Photo'),
            ),
          ],

          const SizedBox(height: 28),

          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Display name',
              prefixIcon: Icon(Icons.person_outline),
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: _usernameController,
            decoration: const InputDecoration(
              labelText: 'Username',
              prefixIcon: Icon(Icons.alternate_email),
              helperText: '3–20 letters, numbers or underscores',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: _bioController,
            maxLines: 4,
            maxLength: 300,
            decoration: const InputDecoration(
              labelText: 'About me',
              hintText: 'Tell people something about yourself...',
              prefixIcon: Icon(Icons.edit_note),
              border: OutlineInputBorder(),
            ),
          ),

          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],

          if (_message != null) ...[
            const SizedBox(height: 12),
            Text(_message!, style: const TextStyle(color: Colors.green)),
          ],

          const SizedBox(height: 12),

          FilledButton.icon(
            onPressed: _saving ? null : _saveProfile,
            icon: const Icon(Icons.save),
            label: Text(_saving ? 'Saving...' : 'Save Profile'),
          ),

          const SizedBox(height: 24),

          const Divider(),

          const Text(
            'Lifebook Membership',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),

          const SizedBox(height: 10),
          const Text('Premium: ₦2,500/month'),
          const Text('Advertiser plan: ₦20,000/week'),
          const Text('Checkout requires secure payment backend setup.'),

          const SizedBox(height: 24),

          OutlinedButton.icon(
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
            label: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
