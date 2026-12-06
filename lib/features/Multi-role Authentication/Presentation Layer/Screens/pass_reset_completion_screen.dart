import 'package:flutter/material.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Presentation%20Layer/Widgets/password_reset_dialog.dart';

class PasswordResetCompletionScreen extends StatefulWidget {
  const PasswordResetCompletionScreen({super.key});

  @override
  State<PasswordResetCompletionScreen> createState() =>
      _PasswordResetCompletionScreenState();
}

class _PasswordResetCompletionScreenState
    extends State<PasswordResetCompletionScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const PasswordResetDialog(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
