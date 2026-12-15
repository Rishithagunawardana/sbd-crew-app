import 'package:flutter/material.dart';
import '../services/api_client.dart';
import '../services/device_services.dart';
import '../state/crew_state.dart';
import '../theme/sbd_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  bool _biometricSupported = true;
  String? _errorMsg;
  bool _prefLoaded = false;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    final avail = await DeviceServices.isBiometricAvailable();
    if (mounted) {
      setState(() => _biometricSupported = avail);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_prefLoaded) {
      _prefLoaded = true;
      _loadSavedEmail();
    }
  }

  Future<void> _loadSavedEmail() async {
    final st = CrewStateScope.of(context);
    final saved = await st.api.getSavedCredentials();
    final email = (saved['email'] as String? ?? '').trim();
    if (email.isNotEmpty && mounted) {
      _emailCtrl.text = email;
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn(CrewState st) async {
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _errorMsg = null;
    });
    final err = await st.signInWithCredentials(
      _emailCtrl.text.trim(),
      _passCtrl.text,
    );
    if (mounted) {
      setState(() {
        _busy = false;
        _errorMsg = err;
      });
    }
  }

  Future<void> _handleBiometrics(CrewState st) async {
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _errorMsg = null;
    });
    final err = await st.signInWithBiometrics(
      fallbackEmail: _emailCtrl.text.trim(),
      fallbackPassword: _passCtrl.text,
    );
    if (mounted) {
      setState(() {
        _busy = false;
        _errorMsg = err;
      });
    }
  }

  void _showServerSettings(BuildContext context, CrewState st) {
    final ctrl = TextEditingController(text: st.api.baseUrl);
    String? testResult;
    bool? testOk;
    bool testing = false;

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            Future<void> runTest() async {
              setModalState(() {
                testing = true;
                testResult = null;
              });
              await st.api.setBaseUrl(ctrl.text);
              final ok = await st.api.testConnection();
              setModalState(() {
                testing = false;
                testOk = ok;
                testResult = ok
                    ? 'Connected to Sales by Design PHP API!'
                    : 'Could not reach ${st.api.baseUrl}/api/crew_app.php';
              });
              setState(() {});
            }

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                0,
                20,
                20 + MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.dns_outlined, color: SbdColors.cobalt),
                      SizedBox(width: 8),
                      Text(
                        'Backend Server URL',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Point the app to your Sales by Design PHP CRM backend.',
                    style: TextStyle(fontSize: 13, color: SbdColors.mutedLight),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: ctrl,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'API Base URL',
                      hintText: 'https://portal.salebydesignhomes.com.au',
                      prefixIcon: Icon(Icons.link_rounded),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ActionChip(
                        avatar: const Icon(Icons.public_rounded, size: 16),
                        label: const Text('Live Portal'),
                        onPressed: () => setModalState(
                          () => ctrl.text = SbdApiClient.defaultLiveBaseUrl,
                        ),
                      ),
                      ActionChip(
                        label: const Text('Localhost (:8000)'),
                        onPressed: () => setModalState(
                          () => ctrl.text = 'http://localhost:8000',
                        ),
                      ),
                      ActionChip(
                        label: const Text('Emulator (10.0.2.2:8000)'),
                        onPressed: () => setModalState(
                          () => ctrl.text = 'http://10.0.2.2:8000',
                        ),
                      ),
                    ],
                  ),
                  if (testResult != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: testOk == true
                            ? SbdColors.emeraldSoft
                            : SbdColors.crimsonSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            testOk == true
                                ? Icons.check_circle_rounded
                                : Icons.error_outline_rounded,
                            color: testOk == true
                                ? SbdColors.emerald
                                : SbdColors.crimson,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              testResult!,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: testOk == true
                                    ? SbdColors.emeraldDark
                                    : SbdColors.crimsonDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: testing ? null : runTest,
                          icon: testing
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.wifi_tethering_rounded, size: 18),
                          label: const Text('Test'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: SbdBigButton(
                          label: 'Save Server',
                          tone: BigButtonTone.cobalt,
                          onPressed: () async {
                            await st.api.setBaseUrl(ctrl.text);
                            if (ctx.mounted) Navigator.pop(ctx);
                            setState(() {});
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final st = CrewStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: SbdColors.obsidian,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Obsidian Executive Hero
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: InkWell(
                        onTap: () => _showServerSettings(context, st),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.18),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.dns_outlined,
                                size: 14,
                                color: Colors.white70,
                              ),
                              const SizedBox(width: 6),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 190),
                                child: Text(
                                  st.api.baseUrl.replaceFirst(RegExp(r'^https?://'), ''),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.tune_rounded,
                                size: 13,
                                color: Colors.white70,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 78,
                      height: 78,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.18),
                          width: 1.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Image.asset(
                        'assets/logo.png',
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Text(
                          'SBD',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Sales by Design · Crew',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'One screen, one job, one big button',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.65),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            ),

            // Elevated Sign-In Sheet
            Expanded(
              flex: 6,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
                decoration: BoxDecoration(
                  color: isDark ? SbdColors.surfaceDark : SbdColors.surfaceLight,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Crew Sign In',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Sign in to sync today\'s assigned truck run from CRM',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: isDark ? SbdColors.mutedDark : SbdColors.mutedLight,
                        ),
                      ),
                      if (_errorMsg != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: SbdColors.crimsonSoft,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: SbdColors.crimson.withOpacity(0.35),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                color: SbdColors.crimson,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _errorMsg!,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: SbdColors.crimsonDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      const Text(
                        'Email Address',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
                          hintText: 'you@salebydesignhomes.com.au',
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Password',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _passCtrl,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _busy ? null : _handleSignIn(st),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                          hintText: 'Enter your CRM password',
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SbdBigButton(
                        label: _busy ? 'Signing In...' : 'Sign In',
                        trailingIcon: _busy ? null : Icons.arrow_forward_rounded,
                        tone: BigButtonTone.emerald,
                        onPressed: _busy ? null : () => _handleSignIn(st),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: TextButton.icon(
                          onPressed: _busy ? null : () => _handleBiometrics(st),
                          icon: Icon(
                            Icons.fingerprint_rounded,
                            size: 22,
                            color: _biometricSupported
                                ? SbdColors.cobalt
                                : SbdColors.mutedLight,
                          ),
                          label: Text(
                            _biometricSupported
                                ? 'Unlock with Fingerprint / Face ID / PIN'
                                : 'Unlock with Device Security',
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: SbdColors.cobalt,
                            textStyle: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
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
      ),
    );
  }
}
