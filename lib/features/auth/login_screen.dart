import 'package:country_picker/country_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_mark.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/grouped_section.dart';
import '../../core/widgets/grouped_text_field.dart';
import '../../core/widgets/reveal.dart';
import '../../l10n/l10n.dart';
import '../../state/app_scope.dart';
import '../app_routes.dart';
import 'auth_validators.dart';
import 'password_visibility_button.dart';
import 'phone_field.dart';
import 'signup_screen.dart';

enum _SignInWith { phone, email }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.presentedFromApp = false});

  /// True when a guest opened sign-in from inside the app: the screen then
  /// offers a back button instead of "continue as guest".
  final bool presentedFromApp;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  _SignInWith _method = _SignInWith.phone;
  Country _country = defaultCountry;
  bool _obscurePassword = true;
  bool _submitting = false;
  bool _submitted = false;

  @override
  void dispose() {
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;

    final scope = AppScope.of(context);
    setState(() => _submitting = true);
    try {
      final user = await scope.authApi.login(
        identifier:
            _method == _SignInWith.phone
                ? AuthValidators.internationalPhone(
                  _country.phoneCode,
                  _phone.text,
                )
                : _email.text.trim(),
        password: _password.text,
      );
      await scope.session.signIn(user);
      TextInput.finishAutofillContext();
      if (!mounted) return;
      AppRoutes.showHome(context);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _submitting = false);
      await showAppAlert(
        context,
        title: context.l10n.loginFailedTitle,
        message: authErrorMessage(context.l10n, error),
      );
    }
  }

  void _continueAsGuest() => AppRoutes.showHome(context);

  void _openSignUp() => Navigator.of(
    context,
  ).push(CupertinoPageRoute<void>(builder: (_) => const SignUpScreen()));

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final validators = AuthValidators(l10n);
    final canPop = widget.presentedFromApp;

    Widget segment(String label) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: Text(
        label,
        style: AppText.subheadline.copyWith(
          color: c.label,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    return Scaffold(
      backgroundColor: c.groupedBackground,
      appBar:
          canPop
              ? AppBar(
                backgroundColor: c.groupedBackground,
                leading: CupertinoNavigationBarBackButton(color: c.accent),
              )
              : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  autovalidateMode:
                      _submitted
                          ? AutovalidateMode.onUserInteraction
                          : AutovalidateMode.disabled,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Reveal(child: Center(child: AppMark(size: 76))),
                      const SizedBox(height: 24),
                      Reveal(
                        order: 1,
                        child: Text(
                          l10n.loginTitle,
                          textAlign: TextAlign.center,
                          style: AppText.title1.copyWith(color: c.label),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Reveal(
                        order: 2,
                        child: Text(
                          l10n.loginSubtitle,
                          textAlign: TextAlign.center,
                          style: AppText.body.copyWith(color: c.secondaryLabel),
                        ),
                      ),
                      const SizedBox(height: 26),
                      Reveal(
                        order: 3,
                        child: CupertinoSlidingSegmentedControl<_SignInWith>(
                          groupValue: _method,
                          backgroundColor: c.fill,
                          thumbColor: c.elevatedCard,
                          onValueChanged: (value) {
                            if (value == null || _submitting) return;
                            HapticFeedback.selectionClick();
                            setState(() => _method = value);
                          },
                          children: {
                            _SignInWith.phone: segment(l10n.loginWithPhone),
                            _SignInWith.email: segment(l10n.loginWithEmail),
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      Reveal(
                        order: 4,
                        child: GroupedSection(
                          children: [
                            // Both fields share one slot and cross-fade.
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child:
                                  _method == _SignInWith.phone
                                      ? PhoneField(
                                        key: const ValueKey('phone'),
                                        controller: _phone,
                                        country: _country,
                                        onCountryChanged:
                                            (country) => setState(
                                              () => _country = country,
                                            ),
                                        validator: validators.phone,
                                        textInputAction: TextInputAction.next,
                                        enabled: !_submitting,
                                        onFieldSubmitted:
                                            (_) =>
                                                _passwordFocus.requestFocus(),
                                      )
                                      : GroupedTextField(
                                        key: const ValueKey('email'),
                                        controller: _email,
                                        placeholder: l10n.fieldEmail,
                                        icon: CupertinoIcons.mail,
                                        validator: validators.email,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        textInputAction: TextInputAction.next,
                                        autofillHints: const [
                                          AutofillHints.email,
                                        ],
                                        leftToRight: true,
                                        enabled: !_submitting,
                                        onFieldSubmitted:
                                            (_) =>
                                                _passwordFocus.requestFocus(),
                                      ),
                            ),
                            GroupedTextField(
                              controller: _password,
                              focusNode: _passwordFocus,
                              placeholder: l10n.fieldPassword,
                              icon: CupertinoIcons.lock,
                              validator: validators.password,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.password],
                              leftToRight: true,
                              enabled: !_submitting,
                              onFieldSubmitted: (_) => _submit(),
                              trailing: PasswordVisibilityButton(
                                obscured: _obscurePassword,
                                onPressed:
                                    () => setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Reveal(
                        order: 5,
                        child: AppButton.filled(
                          label: l10n.loginButton,
                          loading: _submitting,
                          onPressed: _submit,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            l10n.loginNoAccount,
                            style: AppText.subheadline.copyWith(
                              color: c.secondaryLabel,
                            ),
                          ),
                          AppButton.plain(
                            label: l10n.loginCreateAccount,
                            onPressed: _submitting ? null : _openSignUp,
                          ),
                        ],
                      ),
                      if (!canPop)
                        Center(
                          child: AppButton.plain(
                            label: l10n.loginContinueAsGuest,
                            color: c.secondaryLabel,
                            onPressed: _submitting ? null : _continueAsGuest,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
