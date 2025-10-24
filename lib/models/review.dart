class ReviewModel {
  int id;
  int fromUserId;
  int toUserId;
  int rating;
  String text;
  DateTime createdAt;


  ReviewModel({required this.id, required this.fromUserId, required this.toUserId, required this.rating, required this.text, required this.createdAt});
}