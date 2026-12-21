import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Respositoreis/exercise_repository.dart';

class DeleteExercise {
  final ExerciseRepository repository;

  DeleteExercise(this.repository);

  Future<void> call(String exerciseId) {
    return repository.deleteExercise(exerciseId);
  }
}
