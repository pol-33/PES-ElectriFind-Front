import 'package:flutter/material.dart';

class StarRating extends StatefulWidget {
  final Function(int) onRatingSelected;
  final int initialRating;

  const StarRating({
    super.key,
    required this.onRatingSelected,
    this.initialRating = 0,
  });

  @override
  StarRatingState createState() => StarRatingState();
}

class StarRatingState extends State<StarRating> {
  late int _selectedRating;

  @override
  void initState() {
    super.initState();
    _selectedRating = widget.initialRating;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 1; i <= 5; i++)
          IconButton(
            onPressed: () {
              setState(() {
                _selectedRating = i;
              });
              widget.onRatingSelected(i);
            },
            icon: _selectedRating >= i
                ? const Icon(Icons.star, color: Colors.amber, size: 30)
                : const Icon(Icons.star_border, color: Colors.amber, size: 30),
          ),
      ],
    );
  }
}