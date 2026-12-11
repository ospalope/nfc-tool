import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nfc_manager/ndef_record.dart';
import 'core/nfc/nfc_helper.dart';
import 'models/nfc_tag_details.dart';
import 'models/ndef_record.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/debug/app_debug.dart';
import 'core/routing/app_router.dart';
import 'core/storage/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/debug_provider.dart';
import 'features/settings/settings_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppDebug.instance.error(
      'FLUTTER',
      '${details.exceptionAsString()}\n${details.stack}',
    );
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppDebug.instance.error('ZONE', '$error\n$stack');
    return false;
  };

  if (kDebugMode) {
    AppDebug.instance.info('APP', 'boot kDebugMode=true');
  }

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  final _router = createAppRouter();
  static const _channel = MethodChannel('com.songoku.nfctool/nfc_launch');

  @override
  void initState() {
    super.initState();
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'tagAvailable') await _takeTag();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _takeTag());
  }

  Future<void> _takeTag() async {
    try {
      final data = await _channel.invokeMapMethod<String, dynamic>('takeTag');
      if (data == null || !mounted) return;
      final records = <NdefRecordModel>[];
      for (final raw in (data['records'] as List)) {
        final r = Map<Object?, Object?>.from(raw as Map);
        try {
          records.add(NfcHelper.convertToModel(NdefRecord(
            typeNameFormat: TypeNameFormat.values[r['tnf'] as int],
            type: r['type'] as Uint8List,
            identifier: r['id'] as Uint8List,
            payload: r['payload'] as Uint8List,
          )));
        } catch (_) {
          // A malformed record must not prevent the remaining records from displaying.
        }
      }
      _router.go('/read', extra: NfcTagDetails(
        uid: data['uid'] as String?,
        technologies: List<String>.from(data['technologies'] as List),
        isNdefSupported: data['isNdefSupported'] as bool,
        isWritable: data['isWritable'] as bool?,
        maxSize: data['maxSize'] as int?,
        records: records,
      ));
    } on PlatformException catch (e) {
      AppDebug.instance.error('NFC', 'NFC launch: $e');
    } on MissingPluginException {
      // Other platforms do not have the Android NFC launch channel.
    }
  }

  @override
  void dispose() {
    _channel.setMethodCallHandler(null);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(settingsProvider);
    final dbg = ref.watch(debugSettingsProvider);

    return MaterialApp.router(
      title: 'NFC Toolbox',
      debugShowCheckedModeBanner: dbg.showBanner,
      themeMode: themeMode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: _router,
    );
  }
}
