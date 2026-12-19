import 'package:flutter/material.dart';

import 'package:physiotrack_app/core/Reusable_widgets/resusable_spaces.dart';
import 'package:physiotrack_app/core/theme/app_spacing.dart';
import 'package:physiotrack_app/core/theme/app_text_style.dart';

import 'package:physiotrack_app/features/Multi-role%20Authentication/Presentation%20Layer/Validators/auth_screen_validation.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Presentation%20Layer/Widgets/qualification_dropdown.dart';

class RegistrationFormFields extends StatefulWidget {
  final String selectedRole;
  final String? selectedQualification;
  final bool showValidationErrors;
  final DateTime? dateOfBirth;
  final ValueChanged<DateTime?> onDateOfBirthChanged;

  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController passwordController;
  final TextEditingController genderController;
  final TextEditingController confirmPasswordController;
  final TextEditingController specializationController;
  final TextEditingController otherQualificationController;

  final ValueChanged<String?> onQualificationChanged;

  const RegistrationFormFields({
    super.key,
    required this.selectedRole,
    required this.selectedQualification,
    required this.showValidationErrors,
    required this.nameController,
    required this.emailController,
    required this.phoneController,
    required this.genderController,
    required this.dateOfBirth,
    required this.onDateOfBirthChanged,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.specializationController,
    required this.otherQualificationController,
    required this.onQualificationChanged,
  });

  @override
  State<RegistrationFormFields> createState() => _RegistrationFormFieldsState();
}

class _RegistrationFormFieldsState extends State<RegistrationFormFields> {
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // =====================================
        // FULL NAME
        // =====================================

        TextFormField(
          controller: widget.nameController,
          keyboardType: TextInputType.name,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.person_outlined),
            hintText: 'Full Name',
            hintStyle: CommonTextStyles.smallBody,
          ),
          validator: (value) {
            return widget.showValidationErrors
                ? AuthFormValidators.validateFullName(value)
                : null;
          },
        ),

        _fieldGap(),

        // =====================================
        // EMAIL ADDRESS
        // =====================================
        TextFormField(
          controller: widget.emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.email_outlined),
            hintText: 'Email Address',
            hintStyle: CommonTextStyles.smallBody,
          ),
          validator: (value) {
            return widget.showValidationErrors
                ? AuthFormValidators.validateEmail(value)
                : null;
          },
        ),

        _fieldGap(),

        // =====================================
        // PHONE NUMBER
        // =====================================
        TextFormField(
          controller: widget.phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.phone_outlined),
            hintText: 'Phone Number',
            hintStyle: CommonTextStyles.smallBody,
          ),
          validator: (value) {
            return widget.showValidationErrors
                ? AuthFormValidators.validatePhoneNumber(value)
                : null;
          },
        ),
        _fieldGap(),

        TextFormField(
          controller: widget.genderController,
          keyboardType: TextInputType.text,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.transgender_outlined),
            hintText: 'Gender',
            hintStyle: CommonTextStyles.smallBody,
          ),
          validator: (value) {
            return widget.showValidationErrors
                ? AuthFormValidators.validatePhoneNumber(value)
                : null;
          },
        ),

        _fieldGap(),

        FormField<DateTime>(
          initialValue: widget.dateOfBirth,
          validator: (value) {
            if (widget.showValidationErrors && value == null) {
              return 'Please select your date of birth';
            }
            return null;
          },
          builder: (field) {
            return InkWell(
              onTap: () async {
                final selectedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime(2000),
                  firstDate: DateTime(1920),
                  lastDate: DateTime.now(),
                );

                if (selectedDate != null) {
                  field.didChange(selectedDate);
                  widget.onDateOfBirthChanged(selectedDate);
                }
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.calendar_today_outlined),
                  hintText: 'Date of Birth',
                  hintStyle: CommonTextStyles.smallBody,
                  errorText: field.errorText,
                ),
                child: Text(
                  widget.dateOfBirth == null
                      ? 'Date of Birth'
                      : '${widget.dateOfBirth!.day}/${widget.dateOfBirth!.month}/${widget.dateOfBirth!.year}',
                ),
              ),
            );
          },
        ),

        // =====================================
        // PHYSIOTHERAPIST-ONLY FIELDS
        // =====================================
        if (widget.selectedRole == 'Physiotherapist') ...[
          _fieldGap(),

          // QUALIFICATION DROPDOWN
          FormField<String>(
            initialValue: widget.selectedQualification,
            validator: (value) {
              return widget.showValidationErrors
                  ? AuthFormValidators.validateQualification(value)
                  : null;
            },
            builder: (field) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  QualificationDropdown(
                    onSelected: (value) {
                      field.didChange(value);
                      widget.onQualificationChanged(value);
                    },
                  ),

                  if (field.hasError)
                    Padding(
                      padding: const EdgeInsets.only(left: 12, top: 6),
                      child: Text(
                        field.errorText!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),

          // OTHER QUALIFICATION
          if (widget.selectedQualification == 'Other') ...[
            _fieldGap(),

            TextFormField(
              controller: widget.otherQualificationController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.edit_outlined),
                hintText: 'Enter Your Qualification',
                hintStyle: CommonTextStyles.smallBody,
              ),
              validator: (value) {
                return widget.showValidationErrors
                    ? AuthFormValidators.validateOtherQualification(value)
                    : null;
              },
            ),
          ],

          _fieldGap(),

          // SPECIALIZATION
          TextFormField(
            controller: widget.specializationController,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.medical_services_outlined),
              hintText: 'Specialization',
              hintStyle: CommonTextStyles.smallBody,
            ),
            validator: (value) {
              return widget.showValidationErrors
                  ? AuthFormValidators.validateSpecialization(value)
                  : null;
            },
          ),
        ],

        _fieldGap(),

        // =====================================
        // PASSWORD
        // =====================================
        TextFormField(
          controller: widget.passwordController,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.lock_outline),
            hintText: 'Password',
            hintStyle: CommonTextStyles.smallBody,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
          ),
          validator: (value) {
            return widget.showValidationErrors
                ? AuthFormValidators.validateRegistrationPassword(value)
                : null;
          },
        ),

        _fieldGap(),

        // =====================================
        // CONFIRM PASSWORD
        // =====================================
        TextFormField(
          controller: widget.confirmPasswordController,
          obscureText: _obscureConfirmPassword,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.lock_outline),
            hintText: 'Confirm Password',
            hintStyle: CommonTextStyles.smallBody,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirmPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
              onPressed: () {
                setState(() {
                  _obscureConfirmPassword = !_obscureConfirmPassword;
                });
              },
            ),
          ),
          validator: (value) {
            return widget.showValidationErrors
                ? AuthFormValidators.validateConfirmPassword(
                    value,
                    widget.passwordController.text,
                  )
                : null;
          },
        ),
      ],
    );
  }

  // =====================================
  // RESPONSIVE GAP BETWEEN FIELDS
  // =====================================

  Widget _fieldGap() {
    return ResponsiveGap(
      mobile: AppSpacing.mobileSmallSpace,
      tablet: AppSpacing.tabletSmallSpace,
      web: AppSpacing.webSmallSpace,
    );
  }
}
