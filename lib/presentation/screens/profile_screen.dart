import 'package:assignment/core/utils/colors.dart';
import 'package:assignment/core/utils/size_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/auth/auth_state.dart';
import '../../core/services/offline_service.dart';
import '../../core/services/app_preferences.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late OfflineService _offlineService;
  bool _isOffline = false;
  int _pendingCount = 0;

  @override
  void initState() {
    super.initState();
    _loadOfflineStatus();
  }

  Future<void> _loadOfflineStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _offlineService = OfflineService(prefs);
    setState(() {
      _isOffline = _offlineService.isOffline();
    });
    _loadPendingCount();
  }

  Future<void> _loadPendingCount() async {
    final operations = await _offlineService.getPendingOperations();
    setState(() {
      _pendingCount = operations.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: CommonColor.BLACK_COLOR,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        title: Text(
          'Profile & Settings',
          style: TextStyle(
            color: Colors.white,
            fontSize: SizeConfig.blockSizeHorizontal * 5.5,
            fontWeight: FontWeight.w700,
            fontFamily: 'Roboto_Bold_Font',
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout,color: Colors.white,),
            onPressed: () {
              _showLogoutDialog(context);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ===== USER PROFILE =====
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: CommonColor.BLACK_COLOR.withOpacity(0.1),
                  spreadRadius: 2.5,
                  blurRadius: 2,
                  offset: Offset(0.0, 0.0),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                    child: Text(
                      authState.userName?.substring(0, 1).toUpperCase() ?? 'U',
                      style: TextStyle(
                        fontSize: 40,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    authState.userName ?? 'User',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    authState.userEmail ?? 'email@example.com',
                    style: TextStyle(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      authState.userId?.startsWith('user_001') == true ||
                          authState.userId?.startsWith('user_004') == true
                          ? 'Organization Admin'
                          : 'Team Member',
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // const SizedBox(height: 16),

          // ===== ORGANIZATION INFO =====
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: CommonColor.BLACK_COLOR.withOpacity(0.1),
                  spreadRadius: 2.5,
                  blurRadius: 2,
                  offset: Offset(0.0, 0.0),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Material(
                color: Colors.transparent,
                child: ListTile(
                  leading: Icon(Icons.business, color: Theme.of(context).primaryColor),
                  title: const Text('Organization'),
                  subtitle: Text(
                    authState.orgId == 'org_a1b2c3'
                        ? 'Nimbus Digital'
                        : 'Harborlight Studios',
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ===== OFFLINE MODE TOGGLE =====
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: CommonColor.BLACK_COLOR.withOpacity(0.1),
                  spreadRadius: 2.5,
                  blurRadius: 2,
                  offset: Offset(0.0, 0.0),
                ),
              ],
            ),
            child:  ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Material(
                color: Colors.transparent,
                child: SwitchListTile(
                  title: const Text('Offline Mode'),
                  subtitle: Text(
                    _isOffline
                        ? 'Data from cache • ${_pendingCount} pending syncs'
                        : 'Online mode',
                  ),
                  secondary: Icon(
                    _isOffline ? Icons.offline_bolt : Icons.wifi,
                    color: _isOffline ? Colors.orange : Colors.green,
                  ),
                  value: _isOffline,
                  onChanged: (value) async {
                    await _offlineService.setOfflineMode(value);
                    setState(() {
                      _isOffline = value;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          value
                              ? '🔴 Offline Mode - Showing cached data'
                              : '🟢 Online Mode - Syncing data',
                        ),
                        backgroundColor: value ? Colors.orange : Colors.green,
                      ),
                    );
                    if (!value) {
                      // Sync pending operations when back online
                      _syncPendingOperations(context);
                    }
                  },
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ===== PENDING OPERATIONS =====
          if (_pendingCount > 0)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: CommonColor.BLACK_COLOR.withOpacity(0.1),
                    spreadRadius: 2.5,
                    blurRadius: 2,
                    offset: Offset(0.0, 0.0),
                  ),
                ],
              ),
              child:  ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Material(
                  color: Colors.transparent,
                  child: ListTile(
                    leading: const Icon(Icons.sync, color: Colors.orange),
                    title: Text('Pending Sync ($_pendingCount)'),
                    subtitle: const Text('Operations queued for sync'),
                    trailing: IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: () {
                        _syncPendingOperations(context);
                      },
                    ),
                    onTap: () {
                      _showPendingOperations(context);
                    },
                  ),
                ),
              ),
            ),

          const SizedBox(height: 10),

          // ===== ABOUT =====
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: CommonColor.BLACK_COLOR.withOpacity(0.1),
                  spreadRadius: 2.5,
                  blurRadius: 2,
                  offset: Offset(0.0, 0.0),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'About',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'TaskFlow v1.0.0',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                    Text(
                    'Project Management Simplified',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // ===== LOGOUT BUTTON =====
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: () {
                _showLogoutDialog(context);
              },
              icon: const Icon(Icons.logout),
              label: const Text('Sign Out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _syncPendingOperations(BuildContext context) async {
    final operations = await _offlineService.getPendingOperations();
    if (operations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No pending operations to sync'),
          backgroundColor: Colors.green,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Syncing ${operations.length} operations...'),
        backgroundColor: Colors.blue,
      ),
    );

    // Simulate sync
    await Future.delayed(const Duration(seconds: 2));

    await _offlineService.clearPendingOperations();
    setState(() {
      _pendingCount = 0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ All operations synced successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showPendingOperations(BuildContext context) async {
    final operations = await _offlineService.getPendingOperations();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pending Operations'),
        content: SizedBox(
          width: double.maxFinite,
          child: operations.isEmpty
              ? const Center(child: Text('No pending operations'))
              : ListView.builder(
            shrinkWrap: true,
            itemCount: operations.length,
            itemBuilder: (context, index) {
              final op = operations[index];
              return ListTile(
                leading: Icon(
                  op['type'] == 'create'
                      ? Icons.add_circle
                      : op['type'] == 'update'
                      ? Icons.edit
                      : Icons.delete,
                  color: Colors.orange,
                ),
                title: Text(op['entity'] ?? 'Operation'),
                subtitle: Text('${op['type']} - ${op['timestamp']}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () async {
                    await _offlineService.removePendingOperation(index);
                    _loadPendingCount();
                    Navigator.pop(context);
                    _showPendingOperations(context);
                  },
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _syncPendingOperations(context);
            },
            child: const Text('Sync All'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              // Clear pending operations on logout? (optional)
              // await _offlineService.clearAllOfflineData();
              context.read<AuthBloc>().add(AuthLogoutRequested());
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}