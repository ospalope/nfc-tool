import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/app_ui.dart';
import '../settings/settings_provider.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  String _themeLabel(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => 'Sistema',
      ThemeMode.light => 'Claro',
      ThemeMode.dark => 'Oscuro',
    };
  }

  IconData _themeIcon(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => Icons.brightness_auto,
      ThemeMode.light => Icons.light_mode,
      ThemeMode.dark => Icons.dark_mode,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Más'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const AppSectionHeader(
            title: 'Apariencia',
            subtitle: 'Toca para cambiar el tema · mantén pulsado para configurar',
          ),
          AppSettingsGroup(
            children: [
              AppSettingsTile(
                icon: _themeIcon(themeMode),
                title: 'Tema',
                subtitle: _themeLabel(themeMode),
                onTap: () => ref.read(settingsProvider.notifier).cycleThemeMode(),
                onLongPress: () => context.push('/settings'),
              ),
            ],
          ),
          const AppSectionHeader(title: 'Biblioteca'),
          AppSettingsGroup(
            children: [
              AppSettingsTile(
                icon: Icons.style_outlined,
                title: 'Plantillas',
                subtitle: 'Datos NDEF guardados',
                onTap: () => context.push('/templates'),
              ),
              AppSettingsTile(
                icon: Icons.history,
                title: 'Historial',
                subtitle: 'Registros de lectura, escritura y tareas + CSV',
                onTap: () => context.push('/history'),
              ),
            ],
          ),
          const AppSectionHeader(title: 'Aplicación'),
          AppSettingsGroup(
            children: [
              AppSettingsTile(
                icon: Icons.settings_outlined,
                title: 'Configuración',
                subtitle: 'Copia de seguridad y restablecimiento',
                onTap: () => context.push('/settings'),
              ),
              AppSettingsTile(
                icon: Icons.bug_report_outlined,
                title: 'Consola de depuración',
                subtitle: 'Registros NFC, APDU y del sistema',
                onTap: () => context.push('/debug'),
              ),
              AppSettingsTile(
                icon: Icons.info_outline,
                title: 'Acerca de y licencias',
                onTap: () => context.push('/about'),
              ),
              AppSettingsTile(
                icon: Icons.school_outlined,
                title: 'Mostrar introducción nuevamente',
                onTap: () => context.go('/onboarding'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
