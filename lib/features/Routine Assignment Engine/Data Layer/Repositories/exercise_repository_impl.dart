import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Entities/exercises.dart';
import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Respositoreis/exercise_repository.dart';

import '../Data Sources/firestore_exercise_data_source.dart';
import '../Models/exercise_model.dart';

class ExerciseRepositoryImpl implements ExerciseRepository {
  final FirestoreExerciseDataSource dataSource;

  ExerciseRepositoryImpl(this.dataSource);

  @override
  Future<void> addExercise(Exercise exercise) {
    return dataSource.addExercise(ExerciseModel.fromEntity(exercise));
  }

  @override
  Future<List<Exercise>> getExercises() async {
    return dataSource.getExercises();
  }

  @override
  Future<void> updateExercise(Exercise exercise) {
    return dataSource.updateExercise(ExerciseModel.fromEntity(exercise));
  }

  @override
  Future<void> deleteExercise(String exerciseId) {
    return dataSource.deleteExercise(exerciseId);
  }
}
