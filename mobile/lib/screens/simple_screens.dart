import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:storage_client/storage_client.dart';
import '../config.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _search = TextEditingController();

  List<Map<String, dynamic>> _users = [];
  Set<String> _following = {};
  bool _loading = true;
  String? _error;

  String get _myId => supabase.auth.currentUser!.id;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    try {
      final profiles = await supabase
          .from('profiles')
          .select('id, username, display_name, bio, avatar_url')
          .neq('id', _myId)
          .order('display_name');

      final follows = await supabase
          .from('follows')
          .select('followed_id')
          .eq('follower_id', _myId);

      if (!mounted) return;

      setState(() {
        _users = List<Map<String, dynamic>>.from(profiles);
        _following = follows
            .map<String>((row) => row['followed_id'].toString())
            .toSet();
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _toggleFollow(String id) async {
    final wasFollowing = _following.contains(id);

    try {
      if (wasFollowing) {
        await supabase
            .from('follows')
            .delete()
            .eq('follower_id', _myId)
            .eq('followed_id', id);
      } else {
        await supabase.from('follows').insert({
          'follower_id': _myId,
          'followed_id': id,
        });
      }

      if (!mounted) return;

      setState(() {
        if (wasFollowing) {
          _following.remove(id);
        } else {
          _following.add(id);
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Follow action failed: $e')),
      );
    }
  }
  Future<void> _showMemberList(bool showFollowers) async {
    try {
      final rows = showFollowers
          ? await supabase
              .from('follows')
              .select('follower_id')
              .eq('followed_id', _myId)
          : await supabase
              .from('follows')
              .select('followed_id')
              .eq('follower_id', _myId);

      final ids = rows
          .map<String>((row) => (showFollowers
                  ? row['follower_id']
                  : row['followed_id'])
              .toString())
          .toList();

      if (!mounted) return;

      if (ids.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(showFollowers
                ? 'You have no followers yet'
                : 'You follow nobody yet'),
          ),
        );
        return;
      }

      final profiles = await supabase
          .from('profiles')
          .select('id, username, display_name, avatar_url')
          .inFilter('id', ids);

      if (!mounted) return;

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (context) {
          final members = List<Map<String, dynamic>>.from(profiles);

          return SafeArea(
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.65,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      showFollowers ? 'My Followers' : 'People I Follow',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: members.length,
                      itemBuilder: (context, index) {
                        final member = members[index];
                        final avatar = member['avatar_url']?.toString();

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundImage:
                                avatar != null && avatar.isNotEmpty
                                    ? NetworkImage(avatar)
                                    : null,
                            child: avatar == null || avatar.isEmpty
                                ? const Icon(Icons.person)
                                : null,
                          ),
                          title: Text(
                            member['display_name'] ?? 'Lifebook Member',
                          ),
                          subtitle: Text('@${member['username'] ?? ''}'),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load members: $e')),
      );
    }
  }  Future<void> _showProfile(Map<String, dynamic> user) async {
    final userId = user['id'].toString();

    try {
      final followers = await supabase
          .from('follows')
          .select('follower_id')
          .eq('followed_id', userId);

      final following = await supabase
          .from('follows')
          .select('followed_id')
          .eq('follower_id', userId);

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (context) {
          final avatar = user['avatar_url']?.toString();

          return AlertDialog(
            title: Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundImage:
                      avatar != null && avatar.isNotEmpty
                          ? NetworkImage(avatar)
                          : null,
                  child: avatar == null || avatar.isEmpty
                      ? const Icon(Icons.person)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(user['display_name'] ?? 'Member'),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('@${user['username'] ?? ''}'),
                const SizedBox(height: 10),
                Text(user['bio'] ?? ''),
                const SizedBox(height: 15),
                Text('Followers: ${followers.length}'),
                Text('Following: ${following.length}'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                  _toggleFollow(userId);
                },
                child: Text(
                  _following.contains(userId) ? 'Unfollow' : 'Follow',
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load profile: $e')),
      );
    }
  }  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();

    final filteredUsers = _users.where((user) {
      final name = (user['display_name'] ?? '').toString().toLowerCase();
      final username = (user['username'] ?? '').toString().toLowerCase();

      return name.contains(query) || username.contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Members'),
        actions: [
          IconButton(
            tooltip: 'My followers',
            icon: const Icon(Icons.people),
            onPressed: () => _showMemberList(true),
          ),
          IconButton(
            tooltip: 'People I follow',
            icon: const Icon(Icons.person_add_alt_1),
            onPressed: () => _showMemberList(false),
          ),
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: _loadUsers,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search by name or username',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _search.clear();
                    setState(() {});
                  },
                ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          if (_loading)
            const Expanded(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Could not load members.'),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _loadUsers,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            )
          else if (filteredUsers.isEmpty)
            const Expanded(
              child: Center(
                child: Text('No members found.'),
              ),
            )
          else
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadUsers,
                child: ListView.builder(
                  itemCount: filteredUsers.length,
                  itemBuilder: (context, index) {
                    final user = filteredUsers[index];
                    final id = user['id'].toString();
                    final avatar = user['avatar_url']?.toString();
                    final isFollowing = _following.contains(id);

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      child: ListTile(
                        onTap: () => _showProfile(user),
                        leading: CircleAvatar(
                          backgroundImage:
                              avatar != null && avatar.isNotEmpty
                                  ? NetworkImage(avatar)
                                  : null,
                          child: avatar == null || avatar.isEmpty
                              ? const Icon(Icons.person)
                              : null,
                        ),
                        title: Text(
                          user['display_name'] ?? 'Lifebook Member',
                        ),
                        subtitle: Text('@${user['username'] ?? ''}'),
                        trailing: TextButton(
                          onPressed: () => _toggleFollow(id),
                          child: Text(
                            isFollowing ? 'Following' : 'Follow',
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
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
