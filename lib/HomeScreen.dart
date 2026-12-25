import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:medx/screens/dashboard_screen.dart';
import 'package:medx/screens/add_medicine.dart';
import 'package:medx/screens/about_screen.dart';
import 'package:medx/services/medicine_service.dart';
import 'package:medx/services/notification_service.dart';
import 'package:medx/auth/data/auth_repository.dart';
import 'package:medx/auth/data/auth_service.dart';
import 'package:medx/auth/logic/auth_controller.dart';
import 'package:medx/theme/theme_controller.dart';
import 'package:medx/widgets/appearance_sheet.dart';
import 'package:medx/widgets/feature_cards_grid.dart';
import 'package:medx/widgets/medicine_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final MedicineService _medicineService = MedicineService();
  late AuthController _authController;
  final ImagePicker _picker = ImagePicker();

  User? get user => FirebaseAuth.instance.currentUser;
  File? _profileImage;
  String _userName = "User";
  StreamSubscription<QuerySnapshot>? _logSubscription;
  String? _lastLogId;

  late AnimationController _animationController;

  // Feature cards data
  final List<FeatureCardItem> _featureCards = const [
    FeatureCardItem(
      icon: Icons.alarm,
      title: "Smart Alerts",
      desc: "Never miss a dose",
      color: Colors.blue,
    ),
    FeatureCardItem(
      icon: Icons.medication,
      title: "Track Pills",
      desc: "Manage pill times",
      color: Colors.orange,
    ),
    FeatureCardItem(
      icon: Icons.insights,
      title: "Health Insights",
      desc: "See daily progress",
      color: Colors.green,
    ),
    FeatureCardItem(
      icon: Icons.favorite,
      title: "Stay Healthy",
      desc: "Build daily habits",
      color: Colors.purple,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _authController = AuthController(AuthRepository(AuthService()));
    _loadProfile();
    _listenToLogs();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _logSubscription?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final currentUser = user;
      if (currentUser == null) return;
      final prefs = await SharedPreferences.getInstance();
      final imagePath = prefs.getString('profile_image_${currentUser.uid}');
      if (imagePath != null && imagePath.isNotEmpty) {
        final file = File(imagePath);
        if (await file.exists()) _profileImage = file;
      }
      final name = prefs.getString('profile_name_${currentUser.uid}');
      if (name != null && name.isNotEmpty) {
        _userName = name;
      } else if (currentUser.displayName != null &&
          currentUser.displayName!.trim().isNotEmpty) {
        _userName = currentUser.displayName!.trim();
      }
      if (mounted) setState(() {});
    } catch (e, st) {
      debugPrint("Error loading profile: $e\n$st");
    }
  }

  Future<void> _saveName(String name) async {
    final currentUser = user;
    if (currentUser == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_name_${currentUser.uid}', name);
    if (mounted) {
      setState(() {
        _userName = name;
      });
    }
  }

  Future<void> _pickImage() async {
    final currentUser = user;
    if (currentUser == null) return;
    final image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (image == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_image_${currentUser.uid}', image.path);
    if (mounted) {
      setState(() {
        _profileImage = File(image.path);
      });
    }
  }

  void _listenToLogs() {
    final currentUser = user;
    if (currentUser == null) return;

    _logSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(currentUser.uid)
        .collection('logs')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snapshot) {
      if (!mounted || snapshot.docs.isEmpty) return;

      final doc = snapshot.docs.first;
      if (_lastLogId == doc.id) return;
      _lastLogId = doc.id;

      final data = doc.data();
      final status = (data['status'] ?? '').toString().toLowerCase();

      if (status == "taken") {
        NotificationService.show(
          title: "Medicine Taken",
          body: "Great! You took your medicine.",
        );
      } else if (status == "missed") {
        NotificationService.show(
          title: "Medicine Missed",
          body: "You missed your medicine.",
        );
      }
    });
  }

  void _editNameDialog() {
    final controller = TextEditingController(text: _userName);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Name"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Enter your name"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isNotEmpty) _saveName(name);
                Navigator.pop(context);
              },
              child: const Text("Save")),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = user;
    if (currentUser == null) return const Scaffold(body: Center(child: Text("User not logged in")));

    return Scaffold(
      drawer: _buildDrawer(),
      appBar: AppBar(centerTitle: true, title: const Text("MedX")),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: FeatureCardsGrid(
                  cards: _featureCards,
                  animationController: _animationController,
                ),
              ),
              _medicineSliver(currentUser.uid),
              const SliverToBoxAdapter(child: SizedBox(height: 88)),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddMedicine())),
        icon: const Icon(Icons.add),
        label: const Text("Add Medicine"),
      ),
    );
  }

  Widget _medicineSliver(String uid) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('medicines')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
              child: _emptyState(),
            ),
          );
        }

        final medicines = snapshot.data!.docs;
        final isCompact = MediaQuery.sizeOf(context).width < 430;
        return SliverPadding(
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 12 : 16,
            vertical: 6,
          ),
          sliver: SliverList.builder(
            itemCount: medicines.length,
            itemBuilder: (context, index) {
              final doc = medicines[index];
              final data = doc.data() as Map<String, dynamic>? ?? {};
              return MedicineCard(
                medicineId: doc.id,
                data: data,
                schedulesStream:
                    _medicineService.getSchedulesForMedicine(doc.id),
                onEdit: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AddMedicine(medicineId: doc.id, existingData: data),
                  ),
                ),
                onDelete: () async =>
                    await _medicineService.deleteMedicine(doc.id),
              );
            },
          ),
        );
      },
    );
  }

  Widget _emptyState() {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.medication_outlined, size: 70, color: muted),
          const SizedBox(height: 16),
          Text(
            "No medicines added yet",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, color: muted),
          ),
        ],
      ),
    );
  }

  Drawer _buildDrawer() {
    final colorScheme = Theme.of(context).colorScheme;
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            DrawerHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: CircleAvatar(
                      radius: 30,
                      backgroundColor: colorScheme.primaryContainer,
                      backgroundImage: _profileImage != null
                          ? FileImage(_profileImage!)
                          : null,
                      child: _profileImage == null
                          ? Icon(Icons.person,
                              size: 32, color: colorScheme.onPrimaryContainer)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: _editNameDialog,
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            _userName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(Icons.edit,
                            size: 16, color: colorScheme.onSurfaceVariant),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? "",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.analytics_outlined),
              title: const Text("Analytics"),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DashboardScreen())),
            ),
            ValueListenableBuilder<ThemeMode>(
              valueListenable: ThemeController.instance,
              builder: (context, mode, _) {
                return ListTile(
                  leading: const Icon(Icons.brightness_6_outlined),
                  title: const Text("Appearance"),
                  subtitle: Text(
                    themeModeLabel(mode),
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
                  onTap: () {
                    final scaffoldNavigator = Navigator.of(context);
                    final rootContext = scaffoldNavigator.context;
                    scaffoldNavigator.pop();
                    showAppearanceSheet(rootContext);
                  },
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text("About"),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen())),
            ),
            const Spacer(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Logout"),
              onTap: () async {
                final navigator = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);
                try {
                  navigator.popUntil((route) => route.isFirst);
                  await _authController.logout();
                } catch (e) {
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text("Failed to log out. Please try again."),
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 20)
          ],
        ),
      ),
    );
  }
}