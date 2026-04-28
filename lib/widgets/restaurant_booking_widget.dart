import 'package:flutter/material.dart';
import '../utils/theme.dart';

class RestaurantBookingWidget extends StatefulWidget {
  final String facilityName;
  final Function(Map<String, dynamic> data)? onSelected;

  const RestaurantBookingWidget({
    super.key,
    required this.facilityName,
    this.onSelected,
  });

  @override
  State<RestaurantBookingWidget> createState() => _RestaurantBookingWidgetState();
}

class _RestaurantBookingWidgetState extends State<RestaurantBookingWidget> {
  String? _selectedTable;
  int _guestCount = 1;

  final List<String> _tables = ['Masa 1', 'Masa 2', 'Masa 3', 'Masa 4', 'Masa 5', 'Pencere Kenarı 1', 'Pencere Kenarı 2'];

  void _notifySelection() {
    if (_selectedTable != null && widget.onSelected != null) {
      widget.onSelected!({
        'tableId': _selectedTable,
        'guests': _guestCount,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Masa Seçimi',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _tables.map((table) {
            bool isSelected = _selectedTable == table;
            return ChoiceChip(
              label: Text(table, style: TextStyle(color: isSelected ? AppTheme.bgPrimary : AppTheme.textPrimary, fontSize: 12)),
              selected: isSelected,
              onSelected: (selected) {
                setState(() => _selectedTable = selected ? table : null);
                _notifySelection();
              },
              selectedColor: AppTheme.gold,
              backgroundColor: AppTheme.bgPrimary,
              side: BorderSide(color: isSelected ? AppTheme.gold : AppTheme.border),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        const Text(
          'Kişi Sayısı',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.bgPrimary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.remove, color: AppTheme.gold),
                onPressed: _guestCount > 1 ? () {
                  setState(() => _guestCount--);
                  _notifySelection();
                } : null,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('$_guestCount', style: const TextStyle(color: AppTheme.gold, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              IconButton(
                icon: const Icon(Icons.add, color: AppTheme.gold),
                onPressed: _guestCount < 10 ? () {
                  setState(() => _guestCount++);
                  _notifySelection();
                } : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
