// lib/screens/main_page.dart
import 'package:flutter/material.dart';
import 'chat_screen.dart';
import 'home_screen.dart';
import 'history_screen.dart';
import 'guide_screen.dart';
import '../services/room_manager.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> with TickerProviderStateMixin {
  int _selectedIndex = 2;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  late AnimationController _fabController;
  late Animation<Offset> _fabSlideAnimation;
  
  bool _isNavBarVisible = true;
  final double _navBarHeight = 75.0;
  final double _fabHeight = 40.0; // Height untuk floating button

  // Daftar halaman
  final List<Widget> _pages = const [
    RoomChatScreen(),
    HistoryScreen(),
    HomeScreen(),
    InfoScreen(),
  ];

  // Config untuk setiap item
  final List<BottomNavItem> _navItems = [
    BottomNavItem(
      icon: Icons.chat_bubble_outline,
      activeIcon: Icons.chat_bubble,
      label: 'Chatbot',
      color: Colors.purple,
    ),
    BottomNavItem(
      icon: Icons.history,
      activeIcon: Icons.history,
      label: 'History',
      color: Colors.purple,
    ),
    BottomNavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
      label: 'Home',
      color: Colors.purple,
    ),
    BottomNavItem(
      icon: Icons.menu_book,
      activeIcon: Icons.menu_book,
      label: 'Guide',
      color: Colors.purple,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _initializeRoom();
    
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    // Animation untuk slide up/down navbar
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, 1),
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));
    
    // Animation untuk FAB (Floating Action Button)
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fabSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 2), // Mulai dari bawah (tersembunyi)
      end: Offset.zero, // Posisi normal
    ).animate(CurvedAnimation(
      parent: _fabController,
      curve: Curves.easeOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    _slideController.dispose();
    _fabController.dispose();
    super.dispose();
  }

  Future<void> _initializeRoom() async {
    final newRoomId = await RoomManager.createNewRoom();
    debugPrint("Room ID baru saat aplikasi dibuka: $newRoomId");
  }

  void _onItemTapped(int index) {
    if (_selectedIndex != index) {
      setState(() {
        _selectedIndex = index;
      });
      _animationController.forward().then((_) {
        _animationController.reverse();
      });
    }
  }

  void _toggleNavBar() {
    setState(() {
      _isNavBarVisible = !_isNavBarVisible;
      if (_isNavBarVisible) {
        _slideController.reverse();
        _fabController.reverse(); // Hide FAB
      } else {
        _slideController.forward();
        _fabController.forward(); // Show FAB
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Main content with padding
          AnimatedPadding(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            padding: EdgeInsets.only(
              bottom: _isNavBarVisible ? _navBarHeight : _fabHeight,
            ),
            child: _pages[_selectedIndex],
          ),
          
          // Floating toggle button (hanya muncul saat navbar tersembunyi)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SlideTransition(
              position: _fabSlideAnimation,
              child: Container(
                height: _fabHeight,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Center(
                  child: GestureDetector(
                    onTap: _toggleNavBar,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.purple[400]!, Colors.purple[700]!],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.purple.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.keyboard_arrow_up,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Tampilkan Menu',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          
          // Draggable Bottom Navigation Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SlideTransition(
              position: _slideAnimation,
              child: GestureDetector(
                onVerticalDragUpdate: (details) {
                  // Swipe down untuk hide
                  if (details.primaryDelta! > 5 && _isNavBarVisible) {
                    _toggleNavBar();
                  }
                  // Swipe up untuk show
                  else if (details.primaryDelta! < -5 && !_isNavBarVisible) {
                    _toggleNavBar();
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    child: Container(
                      color: Colors.white,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Drag indicator & hide button
                          GestureDetector(
                            onTap: _toggleNavBar,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              color: Colors.transparent,
                              child: Column(
                                children: [
                                  // Drag handle
                                  Container(
                                    width: 40,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: Colors.grey[300],
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          
                          // Navigation items
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 5,
                              right: 5,
                              bottom: 10,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: List.generate(_navItems.length, (index) {
                                return _buildNavItem(index);
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index) {
    final item = _navItems[index];
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 16 : 12,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    item.color.withOpacity(0.2),
                    item.color.withOpacity(0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: isSelected 
                  ? _scaleAnimation 
                  : const AlwaysStoppedAnimation(1.0),
              child: Icon(
                isSelected ? item.activeIcon : item.icon,
                color: isSelected ? item.color : item.color.withOpacity(0.4),
                size: isSelected ? 24 : 22,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(height: 4),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                style: TextStyle(
                  color: item.color,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
                child: Text(item.label),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class BottomNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final Color color;

  BottomNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.color,
  });
}