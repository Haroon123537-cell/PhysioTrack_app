import 'package:flutter/material.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Entities/exercises.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Usecase/get_exercises.dart';

class ExerciseProvider extends ChangeNotifier {
  final GetExercises getExercises;

  ExerciseProvider({required this.getExercises});

  List<Exercise> exercises = [];

  bool isLoading = false;
  String? errorMessage;

  Future<void> fetchExercises() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      exercises = await getExercises.call();
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
