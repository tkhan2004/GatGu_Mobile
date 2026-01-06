import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:drowsiness_detection_app/core/constants/app_colors.dart';
import 'package:drowsiness_detection_app/core/constants/app_strings.dart';
import 'package:drowsiness_detection_app/data/repositories/trip_repository.dart';
import 'package:drowsiness_detection_app/data/models/trip_model.dart';

/// History page - Trip history list
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final _repository = TripRepository();
  List<TripModel> _trips = [];
  bool _isLoading = false;
  String _selectedPeriod = 'THIS_WEEK';

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    setState(() => _isLoading = true);
    try {
      final trips = await _repository.getTrips(period: _selectedPeriod);
      setState(() {
        _trips = trips;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.tripHistory),
      ),
      body: Column(
        children: [
          // Period Filter
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _PeriodChip(
                  label: AppStrings.today,
                  value: 'TODAY',
                  selected: _selectedPeriod == 'TODAY',
                  onTap: () {
                    setState(() => _selectedPeriod = 'TODAY');
                    _loadTrips();
                  },
                ),
                const SizedBox(width: 8),
                _PeriodChip(
                  label: AppStrings.week,
                  value: 'THIS_WEEK',
                  selected: _selectedPeriod == 'THIS_WEEK',
                  onTap: () {
                    setState(() => _selectedPeriod = 'THIS_WEEK');
                    _loadTrips();
                  },
                ),
                const SizedBox(width: 8),
                _PeriodChip(
                  label: AppStrings.month,
                  value: 'THIS_MONTH',
                  selected: _selectedPeriod == 'THIS_MONTH',
                  onTap: () {
                    setState(() => _selectedPeriod = 'THIS_MONTH');
                    _loadTrips();
                  },
                ),
                const SizedBox(width: 8),
                _PeriodChip(
                  label: AppStrings.year,
                  value: 'THIS_YEAR',
                  selected: _selectedPeriod == 'THIS_YEAR',
                  onTap: () {
                    setState(() => _selectedPeriod = 'THIS_YEAR');
                    _loadTrips();
                  },
                ),
              ],
            ),
          ),

          // Trip List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _trips.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.history,
                              size: 64,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              AppStrings.noTrips,
                              style: TextStyle(
                                fontSize: 16,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _trips.length,
                        padding: const EdgeInsets.all(16),
                        itemBuilder: (context, index) {
                          final trip = _trips[index];
                          return _TripCard(trip: trip);
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  final String label;
  final String value;
  final bool selected;
  final VoidCallback onTap;

  const _PeriodChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryBlue : AppColors.backgroundCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primaryBlue : AppColors.borderLight,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.textWhite : AppColors.textPrimary,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  final TripModel trip;

  const _TripCard({required this.trip});

  @override
  Widget build(BuildContext context) {
    final duration = trip.durationMinutes ?? 0;
    final detections = trip.totalDetections ?? 0;
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          // TODO: Navigate to trip details
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tính năng chi tiết chuyến đi đang được phát triển')),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Text(
                    dateFormat.format(trip.startTime),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: trip.status == 'FINISHED'
                          ? AppColors.statusAwake.withValues(alpha: 0.1)
                          : AppColors.statusDistracted.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      trip.status == 'FINISHED' ? 'Hoàn thành' : 'Đang diễn ra',
                      style: TextStyle(
                        fontSize: 12,
                        color: trip.status == 'FINISHED'
                            ? AppColors.statusAwake
                            : AppColors.statusDistracted,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatItem(
                      icon: Icons.access_time,
                      label: AppStrings.duration,
                      value: '${duration}m',
                    ),
                  ),
                  Expanded(
                    child: _StatItem(
                      icon: Icons.warning,
                      label: AppStrings.detections,
                      value: '$detections',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primaryBlue),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryBlue,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
