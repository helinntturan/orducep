import 'package:flutter/material.dart';
import '../utils/theme.dart';

class RestaurantBookingWidget extends StatefulWidget {
  final String facilityName;
  final Function(Map<String, dynamic>) onSelected;

  const RestaurantBookingWidget({
    super.key,
    required this.facilityName,
    required this.onSelected,
  });

  @override
  State<RestaurantBookingWidget> createState() => _RestaurantBookingWidgetState();
}

class _RestaurantBookingWidgetState extends State<RestaurantBookingWidget> {
  int guestCount = 1;
  String selectedSalon = 'Ana Salon';
  String? selectedTableId;

  final List<Map<String, dynamic>> tables = [
    {'id': '10', 'capacity': 4, 'type': 'rect', 'x': 0, 'y': 0},
    {'id': '11', 'capacity': 2, 'type': 'rect', 'x': 1, 'y': 0},
    {'id': '12', 'capacity': 2, 'type': 'rect', 'x': 2, 'y': 0},
    {'id': '20', 'capacity': 4, 'type': 'diamond', 'x': 0.5, 'y': 1},
    {'id': '21', 'capacity': 2, 'type': 'diamond', 'x': 1.5, 'y': 1},
    {'id': '22', 'capacity': 4, 'type': 'diamond', 'x': 2.5, 'y': 1},
    {'id': '30', 'capacity': 4, 'type': 'circle', 'x': 2, 'y': 2},
    {'id': '40', 'capacity': 4, 'type': 'circle', 'x': 1.5, 'y': 3},
    {'id': '41', 'capacity': 4, 'type': 'circle', 'x': 2.5, 'y': 3},
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Kişi Sayısı', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppTheme.bgSecondary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: guestCount,
              isExpanded: true,
              dropdownColor: AppTheme.bgSecondary,
              items: List.generate(10, (index) => index + 1)
                  .map((e) => DropdownMenuItem(value: e, child: Text('$e Kişi')))
                  .toList(),
              onChanged: (v) => setState(() => guestCount = v!),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Salon Seçimi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            DropdownButton<String>(
              value: selectedSalon,
              underline: const SizedBox(),
              items: ['Ana Salon', 'Teras', 'VİP Salon']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 14, color: AppTheme.gold))))
                  .toList(),
              onChanged: (v) => setState(() => selectedSalon = v!),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text('İnteraktif Masa Planı', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const Text('Seçmek istediğiniz masanın üzerine dokunabilirsiniz.', style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
        const SizedBox(height: 16),
        AspectRatio(
          aspectRatio: 1,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppTheme.border),
            ),
            child: LayoutBuilder(builder: (context, constraints) {
              double unit = constraints.maxWidth / 4;
              return Stack(
                children: tables.map((table) {
                  bool isSelected = selectedTableId == table['id'];
                  return Positioned(
                    left: table['x'] * unit,
                    top: table['y'] * unit,
                    child: GestureDetector(
                      onTap: () {
                        setState(() => selectedTableId = table['id']);
                        widget.onSelected({
                          'tableId': table['id'],
                          'capacity': table['capacity'],
                          'salon': selectedSalon,
                          'guests': guestCount,
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: unit * 0.8,
                        height: unit * 0.8,
                        decoration: BoxDecoration(
                          color: isSelected ? AppTheme.gold.withOpacity(0.2) : Colors.white.withOpacity(0.05),
                          border: Border.all(
                            color: isSelected ? AppTheme.gold : AppTheme.border,
                            width: isSelected ? 2 : 1,
                          ),
                          shape: table['type'] == 'circle' ? BoxShape.circle : BoxShape.rectangle,
                          borderRadius: table['type'] == 'rect' ? BorderRadius.circular(8) : (table['type'] == 'diamond' ? BorderRadius.circular(4) : null),
                        ),
                        child: Transform.rotate(
                          angle: table['type'] == 'diamond' ? 0.785 : 0,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(table['id'], style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? AppTheme.gold : AppTheme.textPrimary)),
                              Text('${table['capacity']}K', style: TextStyle(fontSize: 10, color: isSelected ? AppTheme.gold.withOpacity(0.7) : AppTheme.textMuted)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            }),
          ),
        ),
      ],
    );
  }
}
