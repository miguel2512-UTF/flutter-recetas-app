class Receta {
  final int id;
  final String title;
  final String time;
  final String difficulty;
  final String category;
  final List<String> ingredients;
  final String steps;
  final String imagePath;
  final bool canEdit;
  final bool canDelete;
  final bool like;

  Receta({
    this.id = 0,
    required this.title,
    required this.time,
    required this.difficulty,
    required this.category,
    required this.ingredients,
    required this.steps,
    required this.imagePath,
    this.canEdit = false,
    this.canDelete = false,
    this.like = false,
  });
}