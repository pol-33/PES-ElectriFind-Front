import 'package:electrifind/models/user.dart';

class ChargingPointEvaluation {
  final int chargingPointId;
  final int rating;
  final String? comment;
  final String? picturePath;
  final User? user;

  ChargingPointEvaluation({
    required this.chargingPointId,
    required this.rating,
    this.comment,
    this.picturePath,
    this.user,
  });

   factory ChargingPointEvaluation.fromJson(Map<String, dynamic> json) {
    return ChargingPointEvaluation(
      chargingPointId: json['charging_point_id'],
      rating: json['rating'],
      comment: json['comment'],
      picturePath: json['picture_path'],
      user: User.fromJson(json['user']), 
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'charging_point_id': chargingPointId,
      'rating': rating,
      'comment': comment,
      'picture_path': picturePath,
      'user': user,
    };
  }
}
