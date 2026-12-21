import 'package:physiotrack_app/features/Routine%20Assignment%20Engine/Domain%20Layer/Entities/exercises.dart';

//import '../../Domain Layer/Entities/exercise.dart';

class ExerciseModel extends Exercise {
  const ExerciseModel({
    required super.id,
    required super.name,
    required super.instructions,
    required super.videoUrl,
    required super.category,
    required super.isActive,
  });

  // Convert Firestore data into ExerciseModel
  factory ExerciseModel.fromMap(Map<String, dynamic> map, String documentId) {
    return ExerciseModel(
      id: documentId,
      name: map['name'] ?? '',
      instructions: map['instructions'] ?? '',
      videoUrl: map['videoUrl'] ?? '',
      category: map['category'] ?? '',
      isActive: map['isActive'] ?? true,
    );
  }

  // Convert ExerciseModel into Firestore data
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'instructions': instructions,
      'videoUrl': videoUrl,
      'category': category,
      'isActive': isActive,
    };
  }

  // Convert Domain Entity into ExerciseModel
  factory ExerciseModel.fromEntity(Exercise exercise) {
    return ExerciseModel(
      id: exercise.id,
      name: exercise.name,
      instructions: exercise.instructions,
      videoUrl: exercise.videoUrl,
      category: exercise.category,
      isActive: exercise.isActive,
    );
  }
}
