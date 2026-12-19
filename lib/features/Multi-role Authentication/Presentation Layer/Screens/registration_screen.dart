import 'package:flutter/material.dart';
import 'package:physiotrack_app/core/Reusable_widgets/responsive_text.dart';
import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/Reusable_widgets/reusable_card.dart';
import 'package:physiotrack_app/core/Routing/auth_routes.dart';
import 'package:physiotrack_app/core/theme/app%20button_theme.dart';
import 'package:physiotrack_app/core/theme/app_colors.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Screens/patient_home_screen.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Entities/user.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Presentation%20Layer/Screens/login_screen.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Presentation%20Layer/Widgets/email_verification_dialog.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Presentation%20Layer/Widgets/role_selection_card.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Presentation%20Layer/Widgets/text_form_fields.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/State%20Management/auth_provider.dart';
import 'package:provider/provider.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  String _selectedRole = 'Patient';
  String? _selectedQualification;
  bool _showValidationErrors = false;
  bool _isSubmitting = false;

  final ScrollController _scroll = ScrollController();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _pass = TextEditingController();
  final TextEditingController _confirmpass = TextEditingController();
  final TextEditingController _specialization = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  DateTime? _dateOfBirth;
  final TextEditingController _gender = TextEditingController();
  final TextEditingController _otherQualificationController =
      TextEditingController();

  final GlobalKey<FormState> _formedKey = GlobalKey<FormState>();

  Future<void> _handleRegistration() async {
    if (_isSubmitting) return;

    setState(() {
      _showValidationErrors = true;
    });

    // Allow RegistrationFormFields to rebuild with validation enabled.
    await WidgetsBinding.instance.endOfFrame;

    if (!mounted) return;

    // Validate all registration fields before contacting Firebase.
    if (!(_formedKey.currentState?.validate() ?? false)) {
      return;
    }
    if (_dateOfBirth == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your date of birth.')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Get AuthProvider.
      final authProvider = context.read<AuthProvider>();

      // Convert selected role into UserRole enum.
      final userRole = _selectedRole == 'Patient'
          ? UserRole.patient
          : UserRole.physiotherapist;

      // Call registration operation.
      final success = await authProvider.registerUser(
        fullName: _name.text.trim(),
        email: _email.text.trim(),
        phoneNumber: _phone.text.trim(),
        password: _pass.text,
        gender: _gender.text,
        dateofbirth: _dateOfBirth!,
        role: userRole,
        qualification: userRole == UserRole.physiotherapist
            ? (_selectedQualification == 'Other'
                  ? _otherQualificationController.text.trim()
                  : _selectedQualification)
            : null,
        specialization: userRole == UserRole.physiotherapist
            ? _specialization.text.trim()
            : null,
      );

      if (!mounted) return;

      if (success) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Verify Your Email'),
            content: const Text(
              'A verification email has been sent to your email address. '
              'Please verify your email and return here.',
            ),
            actions: [
              TextButton(
                onPressed: _checkVerificationAndContinue,
                child: const Text("I've Verified"),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.errorMessage ?? 'Registration failed.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registration failed: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _checkVerificationAndContinue() async {
    final authProvider = context.read<AuthProvider>();

    final isVerified = await authProvider.checkEmailVerification();

    if (!mounted) return;

    if (!isVerified) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your email is not verified yet.')),
      );
      return;
    }

    // Close the verification email message dialog.
    Navigator.pop(context);

    // Show your existing success popup.
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const EmailVerificationDialogpopup(),
    );

    // Wait for the popup loading animation.
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // Close success popup.
    Navigator.pop(context);

    // Navigate to Patient Dashboard.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => PatientHomeScreen()),
    );
  }

  void _hideValidationErrors() {
    if (!_showValidationErrors) return;

    setState(() {
      _showValidationErrors = false;
    });

    _formedKey.currentState?.reset();
  }

  @override
  void dispose() {
    _scroll.dispose();
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _gender.dispose();
    _confirmpass.dispose();
    _specialization.dispose();
    _otherQualificationController.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final buttonPadding = width < 600
        ? AppSpacing.mobileLargeSpace
        : width < 1024
        ? AppSpacing.tabletLargeSpace
        : AppSpacing.webLargeSpace;

    final footerSpacing = width < 600
        ? AppSpacing.mobileSmallSpace
        : width < 1024
        ? AppSpacing.tabletSmallSpace
        : AppSpacing.webSmallSpace;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _hideValidationErrors(),
        child: SafeArea(
          child: Scrollbar(
            controller: _scroll,
            thumbVisibility: true,
            interactive: true,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              controller: _scroll,
              child: Center(
                child: Column(
                  children: [
                    //First gap till logo
                    ResponsiveGap(
                      mobile: AppSpacing.mobileSmallSpace,
                      tablet: AppSpacing.tabletSmallSpace,
                      web: AppSpacing.webSmallSpace,
                    ),

                    //This is our app logo in signupscreen
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;

                        late double logoWidth;
                        late double logoHeight;

                        if (width < 600) {
                          logoWidth = 150;
                          logoHeight = 120;
                        } else if (width < 1024) {
                          logoWidth = 200;
                          logoHeight = 160;
                        } else {
                          logoWidth = 250;
                          logoHeight = 180;
                        }

                        return Center(
                          child: Image.asset(
                            'assets/images/logo.png',
                            width: logoWidth,
                            height: logoHeight,
                            fit: BoxFit.contain,
                          ),
                        );
                      },
                    ),
                    //Space b.w logo and main heading
                    ResponsiveGap(
                      mobile: AppSpacing.mobileSmallSpace,
                      tablet: AppSpacing.tabletSmallSpace,
                      web: AppSpacing.webSmallSpace,
                    ),
                    //This is our main heading
                    ResponsiveText(
                      text: "Create Your Account",
                      type: AppTextType.mainHeading,
                      textAlign: TextAlign.center,
                    ),
                    //This is a space b.w main heading and resgisrtation form
                    ResponsiveGap(
                      mobile: AppSpacing.mobileSmallSpace,
                      tablet: AppSpacing.tabletSmallSpace,
                      web: AppSpacing.webSmallSpace,
                    ),
                    //This is our registration form with multiple fields
                    ResponsiveFormCard(
                      child: Form(
                        autovalidateMode: _showValidationErrors
                            ? AutovalidateMode.always
                            : AutovalidateMode.disabled,
                        key: _formedKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            //gap b.w top till role card
                            ResponsiveGap(
                              mobile: AppSpacing.mobileVerySmallSpace,
                              tablet: AppSpacing.tabletVerySmallSpace,
                              web: AppSpacing.webVerySmallSpace,
                            ),
                            //sub-heading
                            ResponsiveText(
                              text: "Select Your Role",
                              type: AppTextType.sectionHeading,
                              textAlign: TextAlign.left,
                            ),
                            ResponsiveGap(
                              mobile: AppSpacing.mobileVerySmallSpace,
                              tablet: AppSpacing.tabletVeryLargeSpace,
                              web: AppSpacing.webVerySmallSpace,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: RoleSelectionCard(
                                    role: 'Patient',
                                    icon: Icons.person_outline,
                                    isSelected: _selectedRole == 'Patient',
                                    onTap: () {
                                      setState(() {
                                        _selectedRole = 'Patient';
                                      });
                                    },
                                  ),
                                ),

                                const SizedBox(width: 12),

                                Expanded(
                                  child: RoleSelectionCard(
                                    role: 'Physiotherapist',
                                    icon: Icons.medical_services_outlined,
                                    isSelected:
                                        _selectedRole == 'Physiotherapist',
                                    onTap: () {
                                      setState(() {
                                        _selectedRole = 'Physiotherapist';
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                            ResponsiveGap(
                              mobile: AppSpacing.mobileMediumSpace,
                              tablet: AppSpacing.tabletMediumSpace,
                              web: AppSpacing.webMediumSpace,
                            ),

                            // Qualification Dropdown
                            ResponsiveGap(
                              mobile: AppSpacing.mobileMediumSpace,
                              tablet: AppSpacing.tabletMediumSpace,
                              web: AppSpacing.webMediumSpace,
                            ),
                            RegistrationFormFields(
                              selectedRole: _selectedRole,
                              selectedQualification: _selectedQualification,
                              showValidationErrors: _showValidationErrors,
                              nameController: _name,
                              emailController: _email,
                              phoneController: _phone,
                              genderController: _gender,
                              dateOfBirth: _dateOfBirth,
                              onDateOfBirthChanged: (date) {
                                setState(() {
                                  _dateOfBirth = date;
                                });
                              },
                              passwordController: _pass,
                              confirmPasswordController: _confirmpass,
                              specializationController: _specialization,
                              otherQualificationController:
                                  _otherQualificationController,

                              onQualificationChanged: (value) {
                                setState(() {
                                  _selectedQualification = value;

                                  if (value != 'Other') {
                                    _otherQualificationController.clear();
                                  }
                                });
                              },
                            ),
                            ResponsiveGap(
                              mobile: AppSpacing.mobileMediumSpace,
                              tablet: AppSpacing.tabletMediumSpace,
                              web: AppSpacing.webMediumSpace,
                            ),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: AppButtonTheme.primary(
                                  horizontalPadding: buttonPadding,
                                ),

                                onPressed: _isSubmitting
                                    ? null
                                    : _handleRegistration,

                                child: _isSubmitting
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : ResponsiveText(
                                        text: "Create Account",
                                        type: AppTextType.button,
                                        customStyle:
                                            CommonTextStyles.primaryButton,
                                      ),
                              ),
                            ),
                            ResponsiveGap(
                              mobile: AppSpacing.mobileMediumSpace,
                              tablet: AppSpacing.tabletMediumSpace,
                              web: AppSpacing.webMediumSpace,
                            ),
                            Row(
                              children: [
                                const Expanded(
                                  child: Divider(
                                    color: AppColors.borderColor,
                                    thickness: 1,
                                    height: 1,
                                  ),
                                ),

                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: ResponsiveText(
                                    text: 'OR',
                                    type: AppTextType.label,
                                    customStyle: CommonTextStyles.label
                                        .copyWith(
                                          color: Colors.grey,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),

                                const Expanded(
                                  child: Divider(
                                    color: AppColors.borderColor,
                                    thickness: 1,
                                    height: 1,
                                  ),
                                ),
                              ],
                            ),
                            ResponsiveGap(
                              mobile: AppSpacing.mobileMediumSpace,
                              tablet: AppSpacing.tabletMediumSpace,
                              web: AppSpacing.webMediumSpace,
                            ),
                            Center(
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: footerSpacing,
                                runSpacing: AppSpacing.mobileVerySmallSpace,
                                children: [
                                  ResponsiveText(
                                    text: "Already have an account?",
                                    type: AppTextType.smallBody,
                                  ),

                                  TextButton(
                                    style: AppButtonTheme.text(
                                      horizontalPadding: 0,
                                    ),
                                    onPressed: () {
                                      AppRoutes.toLogin(
                                        context,
                                        builder: (_) => const LoginScreen(),
                                      );
                                    },
                                    child: ResponsiveText(
                                      text: 'Login',
                                      type: AppTextType.smallBody,
                                      customStyle: CommonTextStyles.smallBody
                                          .copyWith(
                                            color: AppColors.primaryColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ResponsiveGap(
                              mobile: AppSpacing.mobileVeryLargeSpace,
                              tablet: AppSpacing.tabletVeryLargeSpace,
                              web: AppSpacing.webVerySmallSpace,
                            ),
                          ],
                        ),
                      ),
                    ),
                    ResponsiveGap(
                      mobile: AppSpacing.mobileVeryLargeSpace,
                      tablet: AppSpacing.tabletVeryLargeSpace,
                      web: AppSpacing.webVerySmallSpace,
                    ),
                    ResponsiveGap(
                      mobile: AppSpacing.mobileVeryLargeSpace,
                      tablet: AppSpacing.tabletVeryLargeSpace,
                      web: AppSpacing.webVerySmallSpace,
                    ),
                    ResponsiveGap(
                      mobile: AppSpacing.mobileVeryLargeSpace,
                      tablet: AppSpacing.tabletVeryLargeSpace,
                      web: AppSpacing.webVerySmallSpace,
                    ),
                    ResponsiveGap(
                      mobile: AppSpacing.mobileVeryLargeSpace,
                      tablet: AppSpacing.tabletVeryLargeSpace,
                      web: AppSpacing.webVerySmallSpace,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
