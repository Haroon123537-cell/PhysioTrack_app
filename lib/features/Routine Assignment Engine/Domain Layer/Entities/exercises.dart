// These are all the instructions required when getting the data from a data source
class Exercise {
  final String id;
  final String name;
  final String instructions;
  final String videoUrl;
  final String category;
  final bool isActive;

  const Exercise({
    required this.id,
    required this.name,
    required this.instructions,
    required this.videoUrl,
    required this.category,
    required this.isActive,
  });
}
