import 'package:cloud_firestore/cloud_firestore.dart';

import '../Models/exercise_model.dart';

class FirestoreExerciseDataSource {
  final FirebaseFirestore firestore;

  FirestoreExerciseDataSource(this.firestore);

  // Add exercise to Firestore
  Future<void> addExercise(ExerciseModel exercise) async {
    await firestore
        .collection('exercises')
        .doc(exercise.id)
        .set(exercise.toMap());
  }

  // Get all active exercises
  Future<List<ExerciseModel>> getExercises() async {
    final snapshot = await firestore
        .collection('exercises')
        .where('isActive', isEqualTo: true)
        .get();

    return snapshot.docs.map((doc) {
      return ExerciseModel.fromMap(doc.data(), doc.id);
    }).toList();
  }

  // Update existing exercise
  Future<void> updateExercise(ExerciseModel exercise) async {
    await firestore
        .collection('exercises')
        .doc(exercise.id)
        .update(exercise.toMap());
  }

  // Delete exercise from Firestore
  Future<void> deleteExercise(String exerciseId) async {
    await firestore.collection('exercises').doc(exerciseId).delete();
  }
}
