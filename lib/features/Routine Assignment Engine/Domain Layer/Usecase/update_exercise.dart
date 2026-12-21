import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Entities/exercises.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Respositoreis/exercise_repository.dart';

class UpdateExercise {
  final ExerciseRepository repository;

  UpdateExercise({required this.repository});

  Future<void> call(Exercise exercise) {
    return repository.updateExercise(exercise);
  }
}
