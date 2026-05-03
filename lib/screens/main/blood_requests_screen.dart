import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../models/blood_request_model.dart';
import '../../providers/app_provider.dart';
import '../../utils/blood_type_helper.dart';
import 'blood_request_detail_screen.dart';

/// Kan İstekleri Ekranı - Toggle Button tasarımı
class BloodRequestsScreen extends StatefulWidget {
  const BloodRequestsScreen({super.key});

  @override
  State<BloodRequestsScreen> createState() => _BloodRequestsScreenState();
}

class _BloodRequestsScreenState extends State<BloodRequestsScreen> {
  bool _showOnlyCompatible = false;
  String? _selectedCity;
  bool _showOnlyUrgent = false;

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final user = appProvider.currentUser;
    final allRequests = appProvider.bloodRequests
        .where((r) => r.isActive)
        .toList();

    // Apply filters
    List<BloodRequestModel> filteredRequests = allRequests;

    if (_selectedCity != null) {
      filteredRequests = filteredRequests
          .where((r) => r.city == _selectedCity)
          .toList();
    }

    if (_showOnlyUrgent) {
      filteredRequests = filteredRequests
          .where(
            (r) =>
                r.urgency == UrgencyLevel.critical ||
                r.urgency == UrgencyLevel.high,
          )
          .toList();
    }

    // Apply compatible filter
    if (_showOnlyCompatible && user != null) {
      filteredRequests = filteredRequests
          .where((r) => BloodTypeHelper.canDonate(user.bloodType, r.bloodType))
          .toList();
    }

    final compatibleCount = user != null
        ? allRequests
              .where(
                (r) => BloodTypeHelper.canDonate(user.bloodType, r.bloodType),
              )
              .length
        : 0;

    return Container(
      color: AppColors.paleRed,
      child: Column(
        children: [
          // Toggle Buttons (Tümü / Bağış Yapabileceklerim)
          _buildToggleButtons(allRequests.length, compatibleCount),

          // Filter Section
          _buildFilterSection(allRequests),

          // Requests List
          Expanded(child: _buildRequestsList(filteredRequests)),
        ],
      ),
    );
  }

  Widget _buildToggleButtons(int totalCount, int compatibleCount) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8),
        ],
      ),
      child: Row(
        children: [
          // Tümü
          Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() => _showOnlyCompatible = false);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: !_showOnlyCompatible
                      ? AppColors.primaryRed
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Tümü',
                      style: TextStyle(
                        color: !_showOnlyCompatible
                            ? AppColors.white
                            : AppColors.darkGrey,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: !_showOnlyCompatible
                            ? AppColors.white.withValues(alpha: 0.25)
                            : AppColors.grey.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$totalCount',
                        style: TextStyle(
                          color: !_showOnlyCompatible
                              ? AppColors.white
                              : AppColors.grey,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bağış Yapabileceklerim
          Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() => _showOnlyCompatible = true);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _showOnlyCompatible
                      ? AppColors.primaryRed
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Bana Uygun',
                      style: TextStyle(
                        color: _showOnlyCompatible
                            ? AppColors.white
                            : AppColors.darkGrey,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _showOnlyCompatible
                            ? AppColors.white.withValues(alpha: 0.25)
                            : AppColors.grey.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$compatibleCount',
                        style: TextStyle(
                          color: _showOnlyCompatible
                              ? AppColors.white
                              : AppColors.grey,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection(List<BloodRequestModel> requests) {
    final cities = requests.map((r) => r.city).toSet().toList()..sort();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // City Filter
          Expanded(
            child: GestureDetector(
              onTap: () => _showCityFilter(cities),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: _selectedCity != null
                      ? AppColors.primaryRed
                      : AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _selectedCity != null
                        ? AppColors.primaryRed
                        : AppColors.lightGrey,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      size: 18,
                      color: _selectedCity != null
                          ? AppColors.white
                          : AppColors.primaryRed,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _selectedCity ?? 'Tüm Şehirler',
                        style: TextStyle(
                          color: _selectedCity != null
                              ? AppColors.white
                              : AppColors.black,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (_selectedCity != null)
                      GestureDetector(
                        onTap: () => setState(() => _selectedCity = null),
                        child: const Icon(
                          Icons.close,
                          size: 16,
                          color: AppColors.white,
                        ),
                      )
                    else
                      Icon(
                        Icons.keyboard_arrow_down,
                        size: 18,
                        color: AppColors.grey,
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Urgent Filter
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() => _showOnlyUrgent = !_showOnlyUrgent);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: _showOnlyUrgent ? AppColors.primaryRed : AppColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _showOnlyUrgent
                      ? AppColors.primaryRed
                      : AppColors.lightGrey,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_rounded,
                    size: 18,
                    color: _showOnlyUrgent
                        ? AppColors.white
                        : AppColors.primaryRed,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Acil',
                    style: TextStyle(
                      color: _showOnlyUrgent
                          ? AppColors.white
                          : AppColors.primaryRed,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCityFilter(List<String> cities) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.lightGrey,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Şehir Seçin',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.public,
                      color: AppColors.primaryRed,
                    ),
                    title: const Text('Tüm Şehirler'),
                    selected: _selectedCity == null,
                    selectedTileColor: AppColors.paleRed,
                    onTap: () {
                      setState(() => _selectedCity = null);
                      Navigator.pop(context);
                    },
                  ),
                  ...cities.map(
                    (city) => ListTile(
                      leading: const Icon(
                        Icons.location_city,
                        color: AppColors.grey,
                      ),
                      title: Text(city),
                      selected: _selectedCity == city,
                      selectedTileColor: AppColors.paleRed,
                      onTap: () {
                        setState(() => _selectedCity = city);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestsList(List<BloodRequestModel> requests) {
    if (requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _showOnlyCompatible
                    ? Icons.volunteer_activism_rounded
                    : Icons.water_drop_outlined,
                size: 48,
                color: AppColors.grey,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _showOnlyCompatible
                  ? 'Bağış yapabileceğiniz istek bulunamadı'
                  : 'Aktif kan isteği bulunamadı',
              style: TextStyle(color: AppColors.grey, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await context.read<AppProvider>().refreshData();
      },
      color: AppColors.primaryRed,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
        itemCount: requests.length,
        itemBuilder: (context, index) {
          return _buildRequestCard(requests[index]);
        },
      ),
    );
  }

  Widget _buildRequestCard(BloodRequestModel request) {
    final isUrgent =
        request.urgency == UrgencyLevel.critical ||
        request.urgency == UrgencyLevel.high;
    final urgencyColor = _getUrgencyColor(request.urgency);
    final daysLeft = request.deadline != null
        ? request.deadline!.difference(DateTime.now()).inDays
        : null;

    return Dismissible(
      key: Key(request.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        // Show call confirmation
        _showContactOptions(request);
        return false;
      },
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.primaryRed, // Kırmızı renk - yeşil değil
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.phone_rounded, color: AppColors.white, size: 28),
            SizedBox(height: 4),
            Text(
              'İletişim',
              style: TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => BloodRequestDetailScreen(request: request),
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: isUrgent ? Border.all(color: urgencyColor, width: 2) : null,
            boxShadow: [
              BoxShadow(
                color: isUrgent
                    ? urgencyColor.withValues(alpha: 0.2)
                    : Colors.black.withValues(alpha: 0.05),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              // Header with blood type
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: isUrgent
                      ? LinearGradient(
                          colors: [
                            urgencyColor,
                            urgencyColor.withValues(alpha: 0.8),
                          ],
                        )
                      : AppColors.primaryGradient,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(18),
                  ),
                ),
                child: Row(
                  children: [
                    // Blood Type Circle
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          request.bloodType,
                          style: TextStyle(
                            color: isUrgent
                                ? urgencyColor
                                : AppColors.primaryRed,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Patient Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            request.patientName,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.water_drop,
                                      color: AppColors.white,
                                      size: 12,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${request.unitsNeeded} Ünite',
                                      style: const TextStyle(
                                        color: AppColors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  request.urgency.displayName,
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Arrow
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: AppColors.white,
                        size: 16,
                      ),
                    ),
                  ],
                ),
              ),
              // Details
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Reason (if exists)
                    if (request.reason != null) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.favorite_rounded,
                            size: 16,
                            color: AppColors.primaryRed.withValues(alpha: 0.7),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '"${request.reason}"',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.darkGrey,
                                fontStyle: FontStyle.italic,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    // Hospital & Location
                    Row(
                      children: [
                        const Icon(
                          Icons.local_hospital_rounded,
                          size: 16,
                          color: AppColors.grey,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            request.hospital,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.darkGrey,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 16,
                          color: AppColors.grey,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${request.district}, ${request.city}',
                          style: TextStyle(fontSize: 13, color: AppColors.grey),
                        ),
                        const Spacer(),
                        // Deadline or Date
                        if (daysLeft != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryRed.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.timer_outlined,
                                  size: 12,
                                  color: AppColors.primaryRed,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  daysLeft <= 0 ? 'Bugün!' : '$daysLeft gün',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryRed,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Text(
                            DateFormat(
                              'dd MMM',
                              'tr',
                            ).format(request.createdAt),
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.grey,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showContactOptions(BloodRequestModel request) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.lightGrey,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              '${request.requesterName} ile İletişim',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      // Launch phone call
                    },
                    icon: const Icon(Icons.phone_rounded),
                    label: const Text('Ara'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryRed,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      // Launch SMS
                    },
                    icon: const Icon(Icons.message_rounded),
                    label: const Text('Mesaj'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryRed,
                      side: const BorderSide(color: AppColors.primaryRed),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Color _getUrgencyColor(UrgencyLevel urgency) {
    switch (urgency) {
      case UrgencyLevel.critical:
        return AppColors.error;
      case UrgencyLevel.high:
        return const Color(0xFFE65100); // Turuncu
      case UrgencyLevel.normal:
        return AppColors.primaryRed; // Kırmızı - yeşil değil
      case UrgencyLevel.low:
        return AppColors.grey;
    }
  }
}
