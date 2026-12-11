import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/app_ui.dart';
import 'settings_provider.dart';
import '../templates/templates_provider.dart';
import '../history/history_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _exportBackup(BuildContext context, WidgetRef ref) async {
    final jsonStr = ref.read(templatesProvider.notifier).exportToJson();
    try {
      await shareAppTempFile(
        fileName: 'nfc_toolbox_backup.json',
        contents: jsonStr,
        mimeType: 'application/json',
        subject: 'NFC Toolbox Backup JSON',
      );
    } catch (e) {
      if (context.mounted) {
        showAppSnack(context, 'Error al crear la copia: $e', isError: true);
      }
    }
  }

  void _importBackup(BuildContext context, WidgetRef ref) async {
    final textController = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Importar copia de seguridad'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Pega el contenido JSON de la copia para importar las plantillas.',
              style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: textController,
              decoration: const InputDecoration(
                hintText: '[{"id":"...","name":"...","records":...}]',
              ),
              maxLines: 8,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Importar')),
        ],
      ),
    );

    if (confirm == true && textController.text.trim().isNotEmpty && context.mounted) {
      final success =
          await ref.read(templatesProvider.notifier).importFromJson(textController.text.trim());
      if (context.mounted) {
        showAppSnack(
          context,
          success ? 'Copia restaurada correctamente' : 'Formato JSON de copia no válido',
          isError: !success,
        );
      }
    }
  }

  void _resetApp(BuildContext context, WidgetRef ref) async {
    final confirm = await confirmAppAction(
      context,
      title: '¿Restablecer la aplicación?',
      message:
          'Se eliminarán todas las plantillas, el historial y la configuración. ¡Esta acción es irreversible!',
      confirmLabel: 'Restablecer todo',
      destructive: true,
    );

    if (confirm) {
      await ref.read(templatesProvider.notifier).clearAll();
      await ref.read(historyProvider.notifier).clearAll();
      if (context.mounted) {
        showAppSnack(context, 'Base de datos de la aplicación borrada');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(settingsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const AppSectionHeader(title: 'Apariencia'),
          AppSettingsGroup(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tema', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(
                      'Claro, oscuro o según el sistema',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto), label: Text('Sistema')),
                          ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode), label: Text('Claro')),
                          ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode), label: Text('Oscuro')),
                        ],
                        selected: {themeMode},
                        onSelectionChanged: (set) {
                          ref.read(settingsProvider.notifier).setThemeMode(set.first);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const AppSectionHeader(title: 'Copia y restauración'),
          AppSettingsGroup(
            children: [
              AppSettingsTile(
                icon: Icons.cloud_upload_outlined,
                title: 'Exportar copia de plantillas',
                subtitle: 'Compartir archivo JSON de respaldo',
                onTap: () => _exportBackup(context, ref),
              ),
              AppSettingsTile(
                icon: Icons.cloud_download_outlined,
                title: 'Importar copia de seguridad',
                subtitle: 'Restaurar desde contenido JSON',
                onTap: () => _importBackup(context, ref),
              ),
            ],
          ),
          const AppSectionHeader(title: 'Base de datos'),
          AppSettingsGroup(
            children: [
              AppSettingsTile(
                icon: Icons.delete_forever_outlined,
                title: 'Borrar datos de la aplicación',
                subtitle: 'Eliminar plantillas, registros y caché de configuración',
                destructive: true,
                onTap: () => _resetApp(context, ref),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
