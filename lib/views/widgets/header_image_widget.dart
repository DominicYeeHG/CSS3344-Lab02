import 'package:flutter/material.dart';

class ImageSection extends StatelessWidget {
  final String imagePath;
  final double? height;

  const ImageSection({
    super.key,
    required this.imagePath,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final image = Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          imagePath,
          fit: BoxFit.cover,
        ),
        const Positioned(
          left: 12,
          bottom: 12,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.all(
                Radius.circular(5),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 5,
              ),
              child: Text(
                'Rajang River, Sibu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ),
      ],
    );

    if (height != null) {
      return SizedBox(
        height: height,
        width: double.infinity,
        child: image,
      );
    }

    return SizedBox.expand(child: image);
  }
}