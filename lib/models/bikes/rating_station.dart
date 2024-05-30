
class StationEvaluation {
  final int? id;
  final int bikeStationId;
  final int rating;
  final String? comment;
  String? picture;
  final String username;

  StationEvaluation({
    this.id,
    required this.bikeStationId,
    required this.rating,
    this.comment,
    this.picture,
    required this.username
  });

   factory StationEvaluation.fromJson(Map<String, dynamic> json) {
    return StationEvaluation(
      id: json['id'],
      bikeStationId: json['bike_station_id'],
      rating: json['rating'],
      comment: json['comment'],
      picture: json['picture'],
      username: json['username']
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'charging_point_id': bikeStationId,
      'rating': rating,
      'comment': comment,
      'picture': picture,
      'username': username
    };
  }
}
