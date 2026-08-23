import 'package:assignment/core/services/notification_service.dart';
import 'package:assignment/core/utils/colors.dart';
import 'package:assignment/core/utils/size_config.dart';
import 'package:assignment/presentation/screens/notifications_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/auth/auth_state.dart';
import 'projects_screen.dart';
import 'profile_screen.dart';
import 'task_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _checkTokenExpiry();
  }

  void _checkTokenExpiry() {
    Future.delayed(const Duration(seconds: 60), () {
      if (mounted) {
        context.read<AuthBloc>().add(AuthCheckTokenExpiry());
        _checkTokenExpiry();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = const [
      ProjectsScreen(),
      TaskListScreen(),
      NotificationsScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      body: screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              spreadRadius: 0,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: BottomNavigationBar(
          elevation: 0,
          backgroundColor: Colors.white,
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: CommonColor.BOTTOM_RED,
          unselectedItemColor: Colors.grey[600],
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.folder),
              label: 'Projects',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.task_alt),
              label: 'Tasks',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.notifications),
              label: 'Notifications',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}