import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/models.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/responsive.dart';

/// US 4.1 — Inventario móvil de farmacia: buscador rápido y ajuste de stock
/// tocando el ítem.
class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = ref
        .watch(inventoryProvider)
        .where((i) => i.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    final low = items.where((i) => i.isLow).length;
    final scale = Responsive.scale(context);
    final hPad = Responsive.screenPadding(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(hPad, 16 * scale, hPad, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Inventario',
                      style: AppTextStyles.ui(size: 16, weight: FontWeight.w700).scaledBy(scale),
                    ),
                  ),
                  if (low > 0)
                    Text(
                      '$low bajo mínimo',
                      style: AppTextStyles.mono(size: 11, color: AppColors.yellow).scaledBy(scale),
                    ),
                ],
              ),
            ),
            Gap(12 * scale),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: hPad),
              child: TextField(
                controller: _search,
                onChanged: (v) => setState(() => _query = v),
                style: AppTextStyles.ui(size: 13, color: AppColors.white).scaledBy(scale),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Buscar medicamento…',
                  hintStyle: AppTextStyles.uiCaption.scaledBy(scale),
                  prefixIcon: Icon(Icons.search, color: AppColors.muted, size: 18 * scale),
                  filled: true,
                  fillColor: AppColors.surface2,
                  contentPadding: EdgeInsets.symmetric(vertical: 12 * scale),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.pink),
                  ),
                ),
              ),
            ),
            Gap(12 * scale),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: Responsive.maxContentWidth(context)),
                  child: ListView.separated(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => Gap(6 * scale),
                    itemBuilder: (_, i) => _InventoryRow(item: items[i]),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InventoryRow extends ConsumerWidget {
  const _InventoryRow({required this.item});
  final InventoryItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = Responsive.scale(context);
    final controller = ref.read(inventoryControllerProvider);
    final color = item.isLow ? AppColors.yellow : AppColors.green;

    return Container(
      padding: EdgeInsets.all(10 * scale),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(color: color, width: 3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: AppTextStyles.ui(size: 12, weight: FontWeight.w700).scaledBy(scale),
                ),
                Text(
                  '${item.presentation} · mín. ${item.minStock}',
                  style: AppTextStyles.uiCaption.scaledBy(scale),
                ),
              ],
            ),
          ),
          _StockButton(icon: Icons.remove, onTap: () => controller.adjustStock(item.id, -1)),
          SizedBox(
            width: 46 * scale,
            child: Text(
              '${item.stock}',
              textAlign: TextAlign.center,
              style: AppTextStyles.mono(
                size: 16,
                weight: FontWeight.w700,
                color: color,
              ).scaledBy(scale),
            ),
          ),
          _StockButton(icon: Icons.add, onTap: () => controller.adjustStock(item.id, 1)),
        ],
      ),
    );
  }
}

class _StockButton extends StatelessWidget {
  const _StockButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scale = Responsive.scale(context);
    return FocusableTap(
      onTap: onTap,
      borderRadius: 6,
      child: Container(
        width: 34 * scale,
        height: 30 * scale,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface3,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 16 * scale, color: AppColors.white),
      ),
    );
  }
}
