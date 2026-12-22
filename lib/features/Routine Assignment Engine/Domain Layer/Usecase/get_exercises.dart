import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Entities/exercises.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Respositoreis/exercise_repository.dart';

class GetExercises {
  final ExerciseRepository repository;

  GetExercises({required this.repository});

  Future<List<Exercise>> call() {
    return repository.getExercises();
  }
}
