import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/models/user_model.dart';
import 'package:wearme/providers/admin_users_provider.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/widgets/admin/dashboard_btn.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  static const routeName = '/AdminUsersScreen';

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _workingUid;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AdminAccessGuard(
        child: Scaffold(
          appBar: AppBar(title: const Text('Manage users')),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    labelText: 'Search name or email',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              Expanded(
                child: StreamBuilder<List<UserModel>>(
                  stream: context.read<AdminUsersProvider>().usersStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text('Unable to load users: ${snapshot.error}'),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final users = context
                        .read<AdminUsersProvider>()
                        .searchUsers(snapshot.data!, _query);
                    if (users.isEmpty) {
                      return const Center(child: Text('No users found.'));
                    }
                    return ListView.builder(
                      itemCount: users.length,
                      itemBuilder: (context, index) => _userTile(users[index]),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );

  Widget _userTile(UserModel user) {
    final isSelf = user.userId.isNotEmpty && user.userId == _currentUid;
    return ListTile(
      leading: CircleAvatar(
        backgroundImage:
            user.userImage.isEmpty ? null : NetworkImage(user.userImage),
        child: user.userImage.isEmpty
            ? const Icon(Icons.person_outline)
            : null,
      ),
      title: Row(
        children: [
          Expanded(child: Text(user.userName.isEmpty ? 'Unnamed user' : user.userName)),
          if (user.isBlocked)
            const Chip(
              label: Text('Blocked'),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
      subtitle: Text(
        '${user.userEmail}\n${user.userRole} · ${_formatDate(user.createdAt)}',
      ),
      isThreeLine: true,
      trailing: _workingUid == user.userId
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : PopupMenuButton<String>(
              enabled: !isSelf && _workingUid == null,
              onSelected: (action) => _confirmAction(user, action),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: user.isBlocked ? 'unblock' : 'block',
                  child: Text(user.isBlocked ? 'Unblock' : 'Block'),
                ),
                PopupMenuItem(
                  value: user.isAdmin ? 'demote' : 'promote',
                  child: Text(user.isAdmin ? 'Remove admin' : 'Make admin'),
                ),
              ],
            ),
    );
  }

  String? get _currentUid => FirebaseAuthHolder.currentUid;

  Future<void> _confirmAction(UserModel user, String action) async {
    final label = switch (action) {
      'block' => 'Block ${user.userName}?',
      'unblock' => 'Unblock ${user.userName}?',
      'promote' => 'Make ${user.userName} an admin?',
      _ => 'Remove admin access from ${user.userName}?',
    };
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(label),
        content: const Text('This change takes effect immediately.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _workingUid = user.userId);
    try {
      final provider = context.read<AdminUsersProvider>();
      switch (action) {
        case 'block':
          await provider.setBlocked(user.userId, true);
          break;
        case 'unblock':
          await provider.setBlocked(user.userId, false);
          break;
        case 'promote':
          await provider.setRole(user.userId, 'admin');
          break;
        case 'demote':
          await provider.setRole(user.userId, 'user');
          break;
      }
    } on FirebaseException catch (error) {
      if (!mounted) return;
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: error.message ?? error.code,
        fct: () {},
      );
    } catch (error) {
      if (!mounted) return;
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: 'Unable to update user: $error',
        fct: () {},
      );
    } finally {
      if (mounted) setState(() => _workingUid = null);
    }
  }

  String _formatDate(Timestamp timestamp) =>
      timestamp.toDate().toLocal().toString().split('.').first;
}

class FirebaseAuthHolder {
  static String? get currentUid => FirebaseAuth.instance.currentUser?.uid;
}
