import 'package:flutter/material.dart';

class TestPatientHomeScreen extends StatelessWidget {
  const TestPatientHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F7F4),

      appBar: AppBar(
        backgroundColor: const Color(0xFF00A889),
        foregroundColor: Colors.white,
        title: const Text(
          'PhysioTrack',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            const Text(
              'Welcome to PhysioTrack! 👋',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172B43),
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Your recovery journey starts here.',
              style: TextStyle(fontSize: 15, color: Color(0xFF172B43)),
            ),

            const SizedBox(height: 30),

            // Test Status Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),

              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_circle, color: Color(0xFF00A889), size: 40),

                  SizedBox(height: 12),

                  Text(
                    'Registration Successful!',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF172B43),
                    ),
                  ),

                  SizedBox(height: 8),

                  Text(
                    'Your account is ready. '
                    'You have successfully reached the test dashboard.',
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Test Feature Cards
            const Text(
              'Your Dashboard',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172B43),
              ),
            ),

            const SizedBox(height: 15),

            _buildCard(
              Icons.fitness_center,
              'My Exercises',
              'Your assigned exercises will appear here.',
            ),

            const SizedBox(height: 12),

            _buildCard(
              Icons.assignment,
              'My Rehabilitation Plan',
              'Your rehabilitation plan will appear here.',
            ),

            const SizedBox(height: 12),

            _buildCard(
              Icons.trending_up,
              'My Progress',
              'Your recovery progress will appear here.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),

      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF00A889), size: 30),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFF172B43),
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
