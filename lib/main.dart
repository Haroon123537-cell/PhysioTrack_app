import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
//import 'package:physiotrack_app/button_test_screen.dart';
//import 'package:physiotrack_app/card_style_testing.dart';
//import 'package:physiotrack_app/core/space_testing.dart';
import 'package:physiotrack_app/core/theme/app_theme.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Data%20Layer/Data%20Sources/firestore_connection_request_data_source.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Data%20Layer/Data%20Sources/firestore_notification_data_source.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Data%20Layer/Data%20Sources/firestore_patient_activity_data_source.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Data%20Layer/Data%20Sources/firestore_user_data_source.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Data%20Layer/Repositories/connection_request_repository_impl.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Data%20Layer/Repositories/notification_repository_impl.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Data%20Layer/Repositories/patient_activity_repository_impl.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Data%20Layer/Repositories/physiotherapist_repository_impl.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/create_notification.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/delete_connection_request.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/delete_notification.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/get_accepted_patients.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/get_patient_activities.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/get_patient_by_id.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/get_patient_details.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/get_patient_notifications.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/get_physiotherapist_by_id.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/get_physiotherapist_patient_activities.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/get_physiotherapist_requests.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/mark_all_notifications_as_read.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/mark_notification_as_read.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/mark_notification_as_unread.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/remove_patient.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/submit_patient_activities.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Domain%20Layer/Usecase/update_connection_request_status.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/connection_request_provider.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/notification_provider.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/patient_activity_provider.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/patient_provider.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Providers/physiotherapist_provider.dart';
import 'package:physiotrack_app/features/Daily%20Patient%20Rehab%20Workspace/Presentation%20Layer/Screens/patient_home_screen.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Data%20Layer/Data%20Sources/firebase_auth_datasource.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Data%20Layer/Data%20Sources/firestore_user_profile.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Data%20Layer/Repositories/auth_repository_impl.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Usecase/change_pass.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Usecase/check_email.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Usecase/get_user_data.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Usecase/login_user.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Usecase/logout_user.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Usecase/pass_reset.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Usecase/register_user.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Domain%20Layer/Usecase/send_verify_link.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Presentation%20Layer/Screens/forget_password_screen.dart';
//import 'package:physiotrack_app/dimension_test.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Presentation%20Layer/Screens/login_screen.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/Presentation%20Layer/Screens/registration_screen.dart';
import 'package:physiotrack_app/features/Multi-role%20Authentication/State%20Management/auth_provider.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Providers/physio_dashboard_provider.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Screens/patient_details_screen.dart';
import 'package:physiotrack_app/features/Patient%20Management/Presentation%20Layer/Screens/physio_dashboard_screen.dart';
import 'package:physiotrack_app/features/Profile%20Management/Data%20Layer/Repositories/profile_repository_impl.dart';
import 'package:physiotrack_app/features/Profile%20Management/Domain%20Layer/Usecase/get_profile_data.dart';
import 'package:physiotrack_app/features/Profile%20Management/Domain%20Layer/Usecase/update_profile_data.dart';
import 'package:physiotrack_app/features/Profile%20Management/Presentation%20Layer/screens/patient_profile_screen.dart';
import 'package:physiotrack_app/features/Profile%20Management/Presentation%20Layer/screens/physio_profile_screen.dart';
import 'package:physiotrack_app/features/Profile%20Management/State%20Management/profile_provider.dart';
import 'package:physiotrack_app/features/Recovery%20analytics%20&%20PDF%20tools/Presentation%20Layer/Screen/patient_progress_screen.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Data%20Layer/Data%20Sources/firestore_exercise_data_source.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Data%20Layer/Data%20Sources/firestore_rehab_plan_data_source.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Data%20Layer/Repositories/exercise_repository_impl.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Data%20Layer/Repositories/rehab_plan_repository_impl.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Usecase/assign_rehab_plan.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Usecase/get_exercises.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Usecase/get_patient_rehab_plans.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Usecase/get_physiotherapist_rehab_plans.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Usecase/get_rehab_plan_by_id.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Usecase/update_plan_status.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Usecase/update_rehab_plan.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Providers/exercise_provider.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Providers/rehab_plan_provider.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Screen/assign_new_plan_screen.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Screen/edit_plan_screen.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Screen/patient_plan_screen.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Presentation%20Layer/Screen/plan_screen.dart';
import 'package:provider/provider.dart';

import 'package:physiotrack_app/features/Multi-role%20Authentication/Presentation%20Layer/Screens/pass_reset_completion_screen.dart';
//import 'package:physiotrack_app/icon_test_screen.dart';
//import 'package:physiotrack_app/input_field_test_screen.dart';
//import 'package:physiotrack_app/text_typography.dart';

import 'firebase_options.dart';

import 'package:physiotrack_app/splash_screen.dart' show SplashScreen;

//import 'package:firebase_messaging/firebase_messaging.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final firestoreUserDataSource = FirestoreUserDataSource();

  final authRepository = AuthRepositoryImpl(
    authDataSource: FirebaseAuthDataSource(),
    firestoreDataSource: firestoreUserDataSource,
  );

  final getCurrentUser = GetCurrentUser(authRepository);
  final loginUser = LoginUser(authRepository);
  final registerUser = RegisterUser(authRepository);
  final logoutUser = LogoutUser(authRepository);
  final checkEmailVerification = CheckEmail(authRepository);
  final sendEmailVerification = SendVerifyLink(authRepository);
  final sendPasswordReset = PassReset(authRepository);
  final changePass = ChangePass(repository: authRepository);

  runApp(
    MultiProvider(
      providers: [
        Provider<GetCurrentUser>.value(value: getCurrentUser),
        ChangeNotifierProvider<AuthProvider>(
          create: (context) => AuthProvider(
            registerUser: registerUser,
            loginUser: loginUser,
            logoutUser: logoutUser,
            getCurrentUser: getCurrentUser,
            checkEmailVerification: checkEmailVerification,
            sendEmailVerification: sendEmailVerification,
            sendPasswordReset: sendPasswordReset,
            changePass: changePass,
            firestoreUserDataSource: firestoreUserDataSource,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) {
            final profileRepository = ProfileRepositoryImpl(
              firestoreDataSource: firestoreUserDataSource,
            );

            return ProfileProvider(
              getProfileData: GetProfileData(profileRepository),
              updateProfileData: UpdateProfileData(profileRepository),
            );
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final repository = ConnectionRequestRepositoryImpl(
              dataSource: FirestoreConnectionRequestDataSource(),
            );

            return ConnectionRequestProvider(
              getPhysiotherapistRequests: GetPhysiotherapistRequests(
                repository: repository,
              ),
              deleteConnectionRequest: DeleteConnectionRequest(repository),
              getPatientDetails: GetPatientDetails(repository: repository),
              updateConnectionRequestStatus: UpdateConnectionRequestStatus(
                repository: repository,
              ),
              getAcceptedPatients: GetAcceptedPatients(repository: repository),
              removePatient: RemovePatient(repository),
              createNotification: CreateNotification(
                NotificationRepositoryImpl(
                  dataSource: FirestoreNotificationDataSource(),
                ),
              ),
            );
          },
        ),
        ChangeNotifierProvider(
          create: (context) => ExerciseProvider(
            getExercises: GetExercises(
              repository: ExerciseRepositoryImpl(
                FirestoreExerciseDataSource(FirebaseFirestore.instance),
              ),
            ),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) {
            final dataSource = FirestoreRehabPlanDataSource(
              firestore: FirebaseFirestore.instance,
            );

            final repository = RehabPlanRepositoryImpl(dataSource: dataSource);

            return RehabPlanProvider(
              assignRehabPlan: AssignRehabPlan(repository: repository),
              getPatientRehabPlans: GetPatientRehabPlans(
                repository: repository,
              ),
              getPhysiotherapistRehabPlans: GetPhysiotherapistRehabPlans(
                repository: repository,
              ),
              getRehabPlanById: GetRehabPlanById(repository: repository),
              updateRehabPlan: UpdateRehabPlan(repository: repository),
              updatePlanStatus: UpdatePlanStatus(repository: repository),
            );
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final dataSource = PhysiotherapistDataSource(
              firestore: FirebaseFirestore.instance,
            );

            final repository = PhysiotherapistRepositoryImpl(
              physiotherapistDataSource: dataSource,
            );

            return PhysiotherapistProvider(
              getPhysiotherapistById: GetPhysiotherapistById(
                repository: repository,
              ),
            );
          },
        ),

        ChangeNotifierProvider(
          create: (_) {
            final dataSource = PhysiotherapistDataSource(
              firestore: FirebaseFirestore.instance,
            );

            final repository = PhysiotherapistRepositoryImpl(
              physiotherapistDataSource: dataSource,
            );

            return PatientProvider(
              getPatientById: GetPatientById(repository: repository),
            );
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final dataSource = FirestoreNotificationDataSource();

            final repository = NotificationRepositoryImpl(
              dataSource: dataSource,
            );

            return NotificationProvider(
              createNotification: CreateNotification(repository),
              getPatientNotifications: GetPatientNotifications(repository),
              markNotificationAsRead: MarkNotificationAsRead(repository),
              markAllNotificationsAsRead: MarkAllNotificationsAsRead(
                repository,
              ),
              deleteNotification: DeleteNotification(repository),
              markNotificationAsUnread: MarkNotificationAsUnread(repository),
            );
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final dataSource = FirestorePatientActivityDataSource(
              firestore: FirebaseFirestore.instance,
            );

            final repository = PatientActivityRepositoryImpl(
              dataSource: dataSource,
            );

            return PatientActivityProvider(
              submitPatientActivities: SubmitPatientActivities(repository),
              getPatientActivities: GetPatientActivities(repository),
              getPhysiotherapistPatientActivities:
                  GetPhysiotherapistPatientActivities(repository),
            );
          },
        ),
        ChangeNotifierProvider(
          create: (context) => PhysioDashboardProvider(
            rehabPlanProvider: context.read<RehabPlanProvider>(),
            patientActivityProvider: context.read<PatientActivityProvider>(),
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: AppTheme.lightTheme,

      initialRoute: '/login',
      routes: {
        '/password-reset-success': (context) =>
            const PasswordResetCompletionScreen(),
        '/patient_home_screen': (context) => const PatientHomeScreen(),
        '/forget_pass': (context) => const ForgetPasswordScreen(),
        '/patient_detail': (context) {
          final patientId =
              ModalRoute.of(context)!.settings.arguments as String;

          return PatientDetailsScreen(patientId: patientId);
        },
        '/physio_dashboard': (context) => const PhysioDashboardScreen(),
        '/patient_profile': (context) => const PatientProfileScreen(),
        '/phsio_profile': (context) => const PhysioProfileScreen(),
        '/patient_progress': (context) => const PatientProgressScreen(),
        //'/patient_home_screen': (context) => const PatientHomeScreen(),
        'edit_plan': (context) {
          final planId = ModalRoute.of(context)!.settings.arguments as String;

          return EditPlanScreen(planId: planId);
        },
        '/assign_plan': (context) => const AssignNewPlanScreen(),
        '/patient_plan_screen': (context) => const PatientPlanScreen(),
        '/plan_screen': (context) => const PlanScreen(),

        //'/icontest': (context) => IconDimensionsTestScreen(),
        //'/inputtestscreen': (context) => InputThemeTestScreen(),
        //'/button_test': (context) => ButtonThemeTestScreen(),
        //'/dimension': (context) => const DimensionsTestScreen(),
        //'/texttesting': (context) => const TypographyTestScreen(),
        //'/spacetesting': (context) => const SpacingTestScreen(),
        //'/cardtheme': (context) => const CardThemeTestScreen(),
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegistrationScreen(),
      },
    );
  }
}
