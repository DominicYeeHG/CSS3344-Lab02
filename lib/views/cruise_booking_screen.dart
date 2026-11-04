import 'package:flutter/material.dart';

import '../viewmodels/cruise_booking_viewmodel.dart';
import 'widgets/action_bar_widget.dart';
import 'widgets/booking_controls_widget.dart';
import 'widgets/description_widget.dart';
import 'widgets/header_image_widget.dart';
import 'widgets/title_section_widget.dart';

class CruiseBookingScreen extends StatelessWidget {
  final CruiseBookingViewModel viewModel;

  const CruiseBookingScreen({
    super.key,
    required this.viewModel,
  });

  List<Widget> _details() {
    return [
      TitleSection(viewModel: viewModel),
      const ButtonSection(),
      TextSection(
        description: viewModel.destination.description,
      ),
      PreferenceSection(viewModel: viewModel),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sibu River Cruise & Heritage'),
        backgroundColor: const Color(0xFF5145CD),
        foregroundColor: Colors.white,
      ),
      body: OrientationBuilder(
        builder: (context, orientation) {
          if (orientation == Orientation.landscape) {
            return Row(
              key: const Key('landscape_layout'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ImageSection(
                    imagePath: viewModel.destination.imagePath,
                  ),
                ),
                Expanded(
                  child: ListView(
                    children: _details(),
                  ),
                ),
              ],
            );
          }

          return ListView(
            key: const Key('portrait_layout'),
            children: [
              ImageSection(
                imagePath: viewModel.destination.imagePath,
                height: 230,
              ),
              ..._details(),
            ],
          );
        },
      ),
    );
  }
}