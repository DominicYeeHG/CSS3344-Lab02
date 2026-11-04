import 'package:flutter/material.dart';

import '../../viewmodels/cruise_booking_viewmodel.dart';

class PreferenceSection extends StatelessWidget {
  final CruiseBookingViewModel viewModel;

  const PreferenceSection({
    super.key,
    required this.viewModel,
  });

  Future<void> _chooseDate(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selected = viewModel.visitDate;

    final initialDate = selected == null || selected.isBefore(today)
        ? today
        : selected;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: DateTime(today.year + 5, 12, 31),
    );

    if (picked != null && context.mounted) {
      viewModel.setVisitDate(picked);
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Select a date';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 18),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Trip Preferences',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Visit Date'),
                subtitle: Text(_formatDate(viewModel.visitDate)),
                trailing: const Icon(Icons.calendar_month),
                onTap: () => _chooseDate(context),
              ),
              const Text('Cruise Package'),
              DropdownButton<String>(
                isExpanded: true,
                value: viewModel.selectedPackage,
                items: CruiseBookingViewModel.packages.map((package) {
                  return DropdownMenuItem<String>(
                    value: package,
                    child: Text(
                      package,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (package) {
                  if (package != null) {
                    viewModel.setPackage(package);
                  }
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Dark Mode'),
                value: viewModel.isDarkMode,
                onChanged: viewModel.setDarkMode,
              ),
            ],
          ),
        ),
      ),
    );
  }
}