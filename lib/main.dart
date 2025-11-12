import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Demo Biometric Login',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const BiometricGate(),
    );
  }
}

class BiometricGate extends StatefulWidget {
  const BiometricGate({super.key});

  @override
  State<BiometricGate> createState() => _BiometricGateState();
}

class _BiometricGateState extends State<BiometricGate> {
  final LocalAuthentication _localAuth = LocalAuthentication();

  bool _deviceSupported = false;
  bool _isAuthenticating = false;
  bool _isAuthenticated = false;
  List<BiometricType> _availableBiometrics = const [];
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _prepareDevice();
  }

  Future<void> _prepareDevice() async {
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      final biometrics = await _localAuth.getAvailableBiometrics();

      if (!mounted) return;

      setState(() {
        _deviceSupported = supported;
        _availableBiometrics = biometrics;
      });

      if (supported && (canCheck || biometrics.isNotEmpty)) {
        await _authenticate();
      } else {
        setState(() {
          _statusMessage =
              'Perangkat tidak memiliki sensor biometrik atau belum ada data biometrik yang terdaftar.';
        });
      }
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() {
        _deviceSupported = false;
        _statusMessage = e.message ?? 'Gagal memeriksa dukungan biometrik.';
      });
    }
  }

  Future<void> _authenticate() async {
    try {
      setState(() {
        _isAuthenticating = true;
        _statusMessage = null;
      });

      final authenticated = await _localAuth.authenticate(
        localizedReason:
            'Gunakan sidik jari atau Face ID untuk membuka aplikasi.',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
          useErrorDialogs: true,
        ),
      );

      if (!mounted) return;
      setState(() {
        _isAuthenticated = authenticated;
        if (!authenticated) {
          _statusMessage = 'Autentikasi dibatalkan atau gagal. Coba lagi.';
        }
      });
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() {
        _statusMessage = e.message ?? 'Autentikasi gagal dijalankan.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isAuthenticating = false;
        });
      }
    }
  }

  Future<void> _cancelAuthentication() async {
    await _localAuth.stopAuthentication();
    if (!mounted) return;
    setState(() {
      _isAuthenticating = false;
      _statusMessage = 'Autentikasi dibatalkan.';
    });
  }

  void _lockAgain() {
    setState(() {
      _isAuthenticated = false;
    });
    _authenticate();
  }

  String _biometricTypesLabel() {
    if (_availableBiometrics.isEmpty) {
      return 'Belum ada data biometrik yang terdaftar.';
    }

    final labels =
        _availableBiometrics
            .map(
              (type) => switch (type) {
                BiometricType.face => 'Face ID / Face Unlock',
                BiometricType.fingerprint => 'Sidik jari',
                BiometricType.iris => 'Pengenalan iris',
                BiometricType.strong => 'Biometrik tingkat tinggi',
                BiometricType.weak => 'Biometrik tingkat dasar',
              },
            )
            .toSet()
            .toList();

    return 'Sensor tersedia: ${labels.join(', ')}';
  }

  @override
  void dispose() {
    _localAuth.stopAuthentication();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isAuthenticated) {
      return HomeScreen(onLogout: _lockAgain);
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Biometric Login')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.fingerprint,
                    size: 72,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Kunci Biometrik',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Gunakan sensor biometrik yang tersedia di perangkat Anda untuk membuka aplikasi ini.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _biometricTypesLabel(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (_statusMessage != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _statusMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed:
                        !_deviceSupported || _isAuthenticating
                            ? null
                            : _authenticate,
                    icon:
                        _isAuthenticating
                            ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            )
                            : const Icon(Icons.lock_open),
                    label: Text(
                      _isAuthenticating ? 'Memindai...' : 'Pindai Biometrik',
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_isAuthenticating)
                    TextButton.icon(
                      onPressed: _cancelAuthentication,
                      icon: const Icon(Icons.close),
                      label: const Text('Batalkan'),
                    ),
                  if (!_deviceSupported)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Perangkat ini tidak mendukung biometrik. Tambahkan PIN/sandi sebagai alternatif.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Selamat Datang'),
        leading: IconButton(
          tooltip: 'Kunci ulang',
          onPressed: onLogout,
          icon: const Icon(Icons.arrow_back_ios_new),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.verified_user,
                size: 96,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                'Autentikasi berhasil!',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Berhasil Login menggunakan Biometrik.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
