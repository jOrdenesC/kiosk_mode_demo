import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kiosk_mode/kiosk_mode.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.immersiveSticky,
    overlays: [],
  );
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  await startKioskMode();
  await WakelockPlus.enable();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kiosk demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B6B4A),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const KioskDemoPage(),
    );
  }
}

class KioskDemoPage extends StatefulWidget {
  const KioskDemoPage({super.key});

  @override
  State<KioskDemoPage> createState() => _KioskDemoPageState();
}

class _KioskDemoPageState extends State<KioskDemoPage> {
  StreamSubscription<KioskMode>? _subscription;
  KioskMode? _mode;
  String? _message;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    try {
      _subscription = watchKioskMode().listen(
        (mode) {
          if (!mounted) return;
          setState(() => _mode = mode);
        },
        onError: (Object error) {
          if (!mounted) return;
          setState(() => _message = '$error');
        },
      );
    } catch (error) {
      _message = '$error';
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) setState(() => _message = '$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = _mode == KioskMode.enabled;
    final status = switch (_mode) {
      KioskMode.enabled => 'Kiosco activo',
      KioskMode.disabled => 'Kiosco inactivo',
      null => 'Consultando…',
    };

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Demo de kiosco',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Al abrir, la app llama a startKioskMode() y mantiene la pantalla encendida. '
                'En Android hace falta tener activada la opción Fijar pantalla.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const Spacer(),
              Icon(
                active ? Icons.lock : Icons.lock_open,
                size: 72,
                color: active
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.outline,
              ),
              const SizedBox(height: 12),
              Text(
                status,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              if (_message != null) ...[
                const SizedBox(height: 12),
                Text(
                  _message!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const Spacer(),
              FilledButton(
                onPressed: _busy ? null : () => _run(startKioskMode),
                child: const Text('Activar kiosco'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _busy ? null : () => _run(stopKioskMode),
                child: const Text('Salir del kiosco'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
