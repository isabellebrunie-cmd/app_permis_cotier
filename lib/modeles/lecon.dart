/// Une page de leçon : un titre, un texte, des balises dessinées, une astuce.
class PageLecon {
  final String titre;
  final String texte;
  final List<String> balises;
  final String? astuce;

  const PageLecon({
    required this.titre,
    required this.texte,
    required this.balises,
    this.astuce,
  });

  factory PageLecon.fromJson(Map<String, dynamic> json) {
    return PageLecon(
      titre: json['titre'] as String,
      texte: json['texte'] as String,
      balises: List<String>.from(json['balises'] as List? ?? []),
      astuce: json['astuce'] as String?,
    );
  }
}
