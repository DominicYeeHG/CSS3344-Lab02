import 'package:flutter/material.dart';

import '../../viewmodels/cruise_booking_viewmodel.dart';

class TitleSection extends StatelessWidget {
  final CruiseBookingViewModel viewModel;

  const TitleSection({
    super.key,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final destination = viewModel.destination;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  destination.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(destination.location),
              ],
            ),
          ),
          IconButton(
            tooltip: viewModel.isStarred ? 'Remove star' : 'Add star',
            onPressed: viewModel.toggleStar,
            icon: Icon(
              viewModel.isStarred ? Icons.star : Icons.star_border,
              color: Colors.amber.shade700,
            ),
          ),
          Text(
            '${viewModel.starCount}',
            key: const Key('star_count'),
          ),
        ],
      ),
    );
  }
}