import 'dart:io';

class ChargingPointEvaluation {
  final int? id;
  final int chargingPointId;
  final int rating;
  final String? comment;
  final String? picture;
  final String username;

  ChargingPointEvaluation({
    this.id,
    required this.chargingPointId,
    required this.rating,
    this.comment,
    this.picture,
    required this.username
  });

   factory ChargingPointEvaluation.fromJson(Map<String, dynamic> json) {
    return ChargingPointEvaluation(
      id: json['id'],
      chargingPointId: json['charging_point_id'],
      rating: json['rating'],
      comment: json['comment'],
      picture: json['picture_path'],
      username: json['username']
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'charging_point_id': chargingPointId,
      'rating': rating,
      'comment': comment,
      'picture': picture,
      'username': username
    };
  }
}
