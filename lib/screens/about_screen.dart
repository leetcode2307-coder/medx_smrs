import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("About MedX"),
        centerTitle: true,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            const SizedBox(height: 10),

            /// App Logo / Icon
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.medication_rounded,
                size: 50,
                color: colorScheme.onPrimaryContainer,
              ),
            ),

            const SizedBox(height: 20),

            /// App Title
            const Text(
              "MedX",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              "Smart Medicine Reminder",
              style: TextStyle(
                fontSize: 15,
                color: colorScheme.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 30),

            /// Description Card
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  "MedX helps users manage their daily medication schedule easily. "
                  "The app provides smart reminders so that no medicine dose is missed. "
                  "Your data is securely stored using Firebase to ensure reliability "
                  "and accessibility across devices.",
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            /// Features
            _featureTile(
              context,
              Icons.notifications_active_outlined,
              "Smart Reminders",
              "Get timely notifications for medicines",
            ),

            const SizedBox(height: 12),

            _featureTile(
              context,
              Icons.medication_outlined,
              "Medicine Management",
              "Add, edit, and manage medicines easily",
            ),

            const SizedBox(height: 12),

            _featureTile(
              context,
              Icons.security_outlined,
              "Secure Data",
              "User data stored safely using Firebase",
            ),

            const SizedBox(height: 30),

            /// Version
            Text(
              "Version 1.0.0",
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 20),

          ],
        ),
      ),
    );
  }

  static Widget _featureTile(
      BuildContext context, IconData icon, String title, String subtitle) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: colorScheme.onPrimaryContainer),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
      ),
    );
  }
}