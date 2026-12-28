class Category {
  final String id;
  final String name;
  final String thumbnail;
  final String description;

  Category({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.description,
  });

  Category.fromJson(Map<String, dynamic> data)
      : id = data['idCategory'],
        name = data['strCategory'],
        thumbnail = data['strCategoryThumb'],
        // Описот содржи нови редови, ги заменуваме со празно место.
        description = (data['strCategoryDescription'] ?? '')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
}
