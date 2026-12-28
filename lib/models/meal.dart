// Кратко јадење од листата: само id, име и слика.
class Meal {
  final String id;
  final String name;
  final String thumbnail;

  Meal({
    required this.id,
    required this.name,
    required this.thumbnail,
  });

  Meal.fromJson(Map<String, dynamic> data)
      : id = data['idMeal'],
        name = data['strMeal'],
        thumbnail = data['strMealThumb'];

  // Ги користиме истите клучеви како API-то, за fromJson да работи и при читање од меморијата.
  Map<String, dynamic> toJson() => {
        'idMeal': id,
        'strMeal': name,
        'strMealThumb': thumbnail,
      };
}
