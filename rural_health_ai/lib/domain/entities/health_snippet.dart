class HealthSnippet {
  const HealthSnippet({
    required this.id,
    required this.disease,
    required this.topic,
    required this.text,
    required this.keywords,
    required this.language,
  });

  final String id;
  final String disease;
  final String topic;
  final String text;
  final List<String> keywords;
  final String language;

  factory HealthSnippet.fromJson(Map<String, dynamic> json) {
    return HealthSnippet(
      id: json['id'] as String,
      disease: json['disease'] as String,
      topic: json['topic'] as String,
      text: json['text'] as String,
      keywords: (json['keywords'] as List<dynamic>? ?? const []).map((item) => item.toString()).toList(),
      language: json['language'] as String? ?? 'en',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'disease': disease,
        'topic': topic,
        'text': text,
        'keywords': keywords,
        'language': language,
      };
}
