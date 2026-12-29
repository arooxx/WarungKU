import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_icon.dart';
import '../../core/widgets/store_scope.dart';
import '../../core/widgets/warung_widgets.dart';

class ThemeSettingsScreen extends StatelessWidget {
  const ThemeSettingsScreen({super.key});

  String _toHex(Color c) {
    final argb = c.toARGB32();
    return '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  Future<void> _pickCustomColor(BuildContext context, String label, Color current, ValueChanged<Color> onPicked) async {
    final palette = [
      AppColors.cobalt,
      AppColors.brandGreen,
      const Color(0xFFC2410C),
      const Color(0xFF7C3AED),
      const Color(0xFF0D9488),
      const Color(0xFF334155),
      const Color(0xFFDC2626),
      AppColors.navy,
      AppColors.cobaltSoft,
    ];
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Pilih Warna $label'),
        content: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: palette.map((col) {
            return InkWell(
              onTap: () {
                onPicked(col);
                Navigator.pop(ctx);
              },
              borderRadius: BorderRadius.circular(24),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: col,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: col.toARGB32() == current.toARGB32() ? Colors.amber : AppColors.outlineLight,
                    width: col.toARGB32() == current.toARGB32() ? 3 : 1,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return ListView(
      padding: EdgeInsets.all(isWide ? 24 : 16),
      children: [
        Text('Tema & Warna', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: context.textMain)),
        const SizedBox(height: 2),
        Text('Sesuaikan tampilan aplikasi untuk kasir dan pemilik', style: TextStyle(fontSize: 12.5, color: context.textMuted)),
        const SizedBox(height: 16),

        // 1. Mode Tampilan (Terang / Gelap)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.outlineCol),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Mode Tampilan', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: context.textMain)),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: context.inputBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.outlineCol),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _ModeBtn(
                        icon: FigmaIcons.sun,
                        label: 'Terang',
                        selected: !store.isDark,
                        onTap: () => store.setDarkMode(false),
                      ),
                    ),
                    Expanded(
                      child: _ModeBtn(
                        icon: FigmaIcons.moon,
                        label: 'Gelap',
                        selected: store.isDark,
                        onTap: () => store.setDarkMode(true),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. Pilihan Tema Siap Pakai (6 Presets with 3 color dots)
        Text('Pilihan Tema Siap Pakai', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: context.textMain)),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth >= 680 ? 3 : 2;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: AppColors.presets.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: isWide ? 2.5 : 2.1,
              ),
              itemBuilder: (_, idx) {
                final preset = AppColors.presets[idx];
                final active = store.selectedPresetId == preset.id;
                return InkWell(
                  onTap: () => store.applyPreset(preset.id),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: active ? preset.primary : context.outlineCol,
                        width: active ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            _Dot(preset.primary),
                            const SizedBox(width: 5),
                            _Dot(preset.dark),
                            const SizedBox(width: 5),
                            _Dot(preset.soft),
                            const Spacer(),
                            if (active)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: preset.primary,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text('Aktif', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                              ),
                          ],
                        ),
                        Text(
                          preset.name,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: context.textMain),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
        const SizedBox(height: 14),

        // 3. Atur Warna Sendiri
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.outlineCol),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Atur Warna Sendiri', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: context.textMain)),
                  TextButton(
                    onPressed: () => store.applyPreset('cobalt'),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                    child: Text('Reset Default', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: context.primaryColor)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _CustomChip(
                      label: 'Utama',
                      hexStr: _toHex(store.primaryColor),
                      color: store.primaryColor,
                      onTap: () => _pickCustomColor(
                        context,
                        'Utama',
                        store.primaryColor,
                        (c) => store.setCustomColors(primary: c),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _CustomChip(
                      label: 'Gelap',
                      hexStr: _toHex(store.darkColor),
                      color: store.darkColor,
                      onTap: () => _pickCustomColor(
                        context,
                        'Gelap',
                        store.darkColor,
                        (c) => store.setCustomColors(dark: c),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _CustomChip(
                      label: 'Lembut',
                      hexStr: _toHex(store.softColor),
                      color: store.softColor,
                      onTap: () => _pickCustomColor(
                        context,
                        'Lembut',
                        store.softColor,
                        (c) => store.setCustomColors(soft: c),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 4. Pratinjau Tampilan
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.outlineCol),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Pratinjau Tampilan', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: context.textMuted)),
                  StatusPill(
                    label: 'Layar Kasir',
                    bgColor: store.primaryColor.withValues(alpha: 0.12),
                    textColor: store.primaryColor,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: context.isDark ? Colors.white : context.inputBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: context.outlineCol),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset('assets/images/brand/logo-warungku-icon-512.png', width: 22, height: 22),
                        const SizedBox(width: 8),
                        const Text('Warung', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy)),
                        const Text('KU', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.brandGreen)),
                      ],
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(backgroundColor: store.primaryColor),
                    child: const Text('Bayar · Rp 24.500'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ModeBtn extends StatelessWidget {
  final FigmaIconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ModeBtn({required this.icon, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? context.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FigmaIcon(icon, size: 17, color: selected ? Colors.white : context.textMuted),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: selected ? Colors.white : context.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final Color color;
  const _Dot(this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: context.outlineCol, width: 0.8),
      ),
    );
  }
}

class _CustomChip extends StatelessWidget {
  final String label;
  final String hexStr;
  final Color color;
  final VoidCallback onTap;
  const _CustomChip({required this.label, required this.hexStr, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: context.inputBg,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: context.outlineCol),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 11, color: context.textMuted)),
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: context.outlineCol),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    hexStr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: context.textMain),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
