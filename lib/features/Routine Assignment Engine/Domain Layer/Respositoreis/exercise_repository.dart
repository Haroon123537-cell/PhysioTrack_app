import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Entities/exercises.dart';

abstract class ExerciseRepository {
  Future<void> addExercise(Exercise exercise);

  Future<List<Exercise>> getExercises();

  Future<void> updateExercise(Exercise exercise);

  Future<void> deleteExercise(String exerciseId);
}
