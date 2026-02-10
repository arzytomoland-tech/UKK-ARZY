class Book {
  final String id;
  final String title;
  final String author;
  final String image;
  final double rating;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.image,
    this.rating = 0.0,
  });


}
