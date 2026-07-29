import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/core_providers.dart';
import '../../../l10n/app_strings.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common/animated_toggles.dart';
import '../../../widgets/common/glass_container.dart';
import '../../../widgets/common/gradient_button.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with TickerProviderStateMixin {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscure = true;
  bool _remember = false;
  bool _emailTouched = false;
  bool _passTouched = false;
  String? _inlineError;
  late final AnimationController _cardIn;
  late final AnimationController _logoBounce;
  late final AnimationController _shake;

  @override
  void initState() {
    super.initState();
    // motion: 400ms easeOutCubic glass card slide-up+fade
    _cardIn = AnimationController(vsync: this, duration: AppMotion.glassCardIn)
      ..forward();
    // motion: 400ms logo bounce on first load only
    _logoBounce = AnimationController(vsync: this, duration: AppMotion.logoBounce)
      ..forward();
    _shake = AnimationController(vsync: this, duration: AppMotion.loginShake);

    final storage = ref.read(storageServiceProvider);
    _remember = storage.rememberMe;
    if (storage.savedEmail != null) {
      _email.text = storage.savedEmail!;
    } else {
      _email.text = 'farmer@nouroj.app';
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _cardIn.dispose();
    _logoBounce.dispose();
    _shake.dispose();
    super.dispose();
  }

  String? _validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return AppStrings.emailRequired;
    if (!v.contains('@') || !v.contains('.')) return AppStrings.emailInvalid;
    return null;
  }

  String? _validatePass(String? v) {
    if (v == null || v.isEmpty) return AppStrings.passwordRequired;
    if (v.length < 6) return AppStrings.passwordShort;
    return null;
  }

  Future<void> _submit() async {
    setState(() {
      _emailTouched = true;
      _passTouched = true;
      _inlineError = null;
    });
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final ok = await ref.read(authProvider.notifier).login(
          _email.text.trim(),
          _password.text,
          remember: _remember,
        );
    if (!mounted) return;
    if (ok) {
      context.go('/home');
    } else {
      setState(() => _inlineError = AppStrings.loginError);
      // motion: 400ms horizontal shake 3x × 8px on bad credentials
      await _shake.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    final logoScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1, end: 1.08), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.08, end: 1), weight: 50),
    ]).animate(CurvedAnimation(parent: _logoBounce, curve: Curves.easeOut));

    final shakeX = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 8), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 8, end: -8), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -8, end: 8), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8, end: -8), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -8, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shake, curve: Curves.easeInOut));

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Agriculture backdrop + dark scrim
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF1B5E20),
                  Color(0xFF0E1512),
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.15),
                    Colors.black.withValues(alpha: 0.75),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: AnimatedPadding(
              duration: AppMotion.banner,
              padding: EdgeInsets.only(bottom: bottom > 0 ? 8 : 0),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  ScaleTransition(
                    scale: logoScale,
                    child: Column(
                      children: [
                        Image.asset(
                          'assets/images/logo.png',
                          width: 80,
                          height: 80,
                          filterQuality: FilterQuality.high,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          AppStrings.appName,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  // Glass card occupies lower ~65%
                  Flexible(
                    flex: 8,
                    child: FadeTransition(
                      opacity: _cardIn,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.12),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: _cardIn,
                            curve: AppMotion.pageCurve,
                          ),
                        ),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.screenH,
                            0,
                            AppSpacing.screenH,
                            AppSpacing.xxl,
                          ),
                          child: AnimatedBuilder(
                            animation: shakeX,
                            builder: (context, child) => Transform.translate(
                              offset: Offset(shakeX.value, 0),
                              child: child,
                            ),
                            child: GlassContainer(
                              child: Form(
                                key: _formKey,
                                autovalidateMode: AutovalidateMode.disabled,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      AppStrings.login,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(color: Colors.white),
                                    ),
                                    const SizedBox(height: AppSpacing.xxl),
                                    TextFormField(
                                      controller: _email,
                                      keyboardType: TextInputType.emailAddress,
                                      style: const TextStyle(color: Colors.white),
                                      onChanged: (_) {
                                        if (_emailTouched) setState(() {});
                                      },
                                      onFieldSubmitted: (_) => setState(
                                        () => _emailTouched = true,
                                      ),
                                      validator: _validateEmail,
                                      decoration: InputDecoration(
                                        labelText: AppStrings.email,
                                        labelStyle: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: 0.8,
                                          ),
                                        ),
                                        errorText: _emailTouched
                                            ? _validateEmail(_email.text)
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.lg),
                                    TextFormField(
                                      controller: _password,
                                      obscureText: _obscure,
                                      style: const TextStyle(color: Colors.white),
                                      onChanged: (_) {
                                        if (_passTouched) setState(() {});
                                      },
                                      validator: _validatePass,
                                      decoration: InputDecoration(
                                        labelText: AppStrings.password,
                                        labelStyle: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: 0.8,
                                          ),
                                        ),
                                        errorText: _passTouched
                                            ? _validatePass(_password.text)
                                            : null,
                                        suffixIcon: IconButton(
                                          onPressed: () => setState(
                                            () => _obscure = !_obscure,
                                          ),
                                          icon: AnimatedSwitcher(
                                            duration: AppMotion.navIcon,
                                            child: Icon(
                                              _obscure
                                                  ? Icons.visibility_outlined
                                                  : Icons.visibility_off_outlined,
                                              key: ValueKey(_obscure),
                                              color: Colors.white70,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    Row(
                                      children: [
                                        AnimatedCheckBox(
                                          value: _remember,
                                          onChanged: (v) =>
                                              setState(() => _remember = v),
                                        ),
                                        Text(
                                          AppStrings.rememberMe,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(color: Colors.white),
                                        ),
                                        const Spacer(),
                                        TextButton(
                                          onPressed: () {},
                                          child: Text(
                                            AppStrings.forgotPassword,
                                            style: TextStyle(
                                              color: AppColors.accent,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (_inlineError != null) ...[
                                      const SizedBox(height: AppSpacing.sm),
                                      Container(
                                        padding: const EdgeInsets.all(
                                          AppSpacing.md,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.error
                                              .withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.chip,
                                          ),
                                        ),
                                        child: Text(
                                          _inlineError!,
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: AppSpacing.xl),
                                    GradientButton(
                                      label: AppStrings.login,
                                      loading: auth.loading,
                                      onPressed: _submit,
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    Text(
                                      'Demo: farmer@nouroj.app / nouroj123',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(color: Colors.white54),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
