class ChargingPointEvaluation {
  final int chargingPointId;
  final int rating;
  final String? comment;
  final String? picturePath;

  ChargingPointEvaluation({
    required this.chargingPointId,
    required this.rating,
    this.comment,
    this.picturePath,
  });

  Map<String, dynamic> toJson() {
    return {
      'charging_point_id': chargingPointId,
      'rating': rating,
      'comment': comment,
      'picture_path': picturePath,
    };
  }
}
