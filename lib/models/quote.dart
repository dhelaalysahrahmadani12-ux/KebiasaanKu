class Quote {
  const Quote({required this.text, required this.author});
  final String text, author;
  factory Quote.fromJson(Map<String, dynamic> json) => Quote(
      text: json['quote'] as String? ?? '',
      author: json['author'] as String? ?? '');
  Map<String, dynamic> toJson() => {'quote': text, 'author': author};
}
