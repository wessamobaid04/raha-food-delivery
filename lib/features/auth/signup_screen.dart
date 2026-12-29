import 'package:country_picker/country_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/grouped_section.dart';
import '../../core/widgets/grouped_text_field.dart';
import '../../l10n/l10n.dart';
import '../../state/app_scope.dart';
import '../app_routes.dart';
import '../shared/large_title_bar.dart';
import 'auth_validators.dart';
import 'password_visibility_button.dart';
import 'phone_field.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();
  Country _country = defaultCountry;
  bool _obscurePassword = true;
  bool _submitting = false;
  bool _submitted = false;

  @override
  void dispose() {
    for (final controller in [_name, _email, _phone, _password, _confirm]) {
      controller.dispose();
    }
    for (final node in [
      _emailFocus,
      _phoneFocus,
      _passwordFocus,
      _confirmFocus,
    ]) {
      node.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;

    final scope = AppScope.of(context);
    setState(() => _submitting = true);
    try {
      final user = await scope.authApi.register(
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: AuthValidators.internationalPhone(
          _country.phoneCode,
          _phone.text,
        ),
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
        title: context.l10n.signupFailedTitle,
        message: authErrorMessage(context.l10n, error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final validators = AuthValidators(l10n);

    return Scaffold(
      body: AutofillGroup(
        child: Form(
          key: _formKey,
          autovalidateMode:
              _submitted
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              LargeTitleBar(
                heroTag: 'signup-nav',
                title: l10n.signupTitle,
                previousPageTitle: l10n.loginButton,
              ),
              SliverSafeArea(
                top: false,
                sliver: SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                  // A single box rather than a lazy list, so every field is
                  // built and validated even when it is scrolled off screen.
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            l10n.signupSubtitle,
                            style: AppText.body.copyWith(
                              color: c.secondaryLabel,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        GroupedSection(
                          header: l10n.signupPersonalSection,
                          children: [
                            GroupedTextField(
                              controller: _name,
                              placeholder: l10n.fieldName,
                              icon: CupertinoIcons.person,
                              validator: validators.name,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.name],
                              enabled: !_submitting,
                              onFieldSubmitted:
                                  (_) => _phoneFocus.requestFocus(),
                            ),
                            PhoneField(
                              controller: _phone,
                              focusNode: _phoneFocus,
                              country: _country,
                              onCountryChanged:
                                  (country) =>
                                      setState(() => _country = country),
                              validator: validators.phone,
                              textInputAction: TextInputAction.next,
                              enabled: !_submitting,
                              onFieldSubmitted:
                                  (_) => _emailFocus.requestFocus(),
                            ),
                            GroupedTextField(
                              controller: _email,
                              focusNode: _emailFocus,
                              placeholder: l10n.fieldEmailOptional,
                              icon: CupertinoIcons.mail,
                              validator: validators.optionalEmail,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                              leftToRight: true,
                              enabled: !_submitting,
                              onFieldSubmitted:
                                  (_) => _passwordFocus.requestFocus(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        GroupedSection(
                          header: l10n.signupSecuritySection,
                          footer: Text(l10n.signupPasswordFooter),
                          children: [
                            GroupedTextField(
                              controller: _password,
                              focusNode: _passwordFocus,
                              placeholder: l10n.fieldPassword,
                              icon: CupertinoIcons.lock,
                              validator: validators.password,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.newPassword],
                              leftToRight: true,
                              enabled: !_submitting,
                              onFieldSubmitted:
                                  (_) => _confirmFocus.requestFocus(),
                              trailing: PasswordVisibilityButton(
                                obscured: _obscurePassword,
                                onPressed:
                                    () => setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    ),
                              ),
                            ),
                            GroupedTextField(
                              controller: _confirm,
                              focusNode: _confirmFocus,
                              placeholder: l10n.fieldConfirmPassword,
                              icon: CupertinoIcons.lock,
                              validator: validators.confirmPassword(
                                () => _password.text,
                              ),
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.newPassword],
                              leftToRight: true,
                              enabled: !_submitting,
                              onFieldSubmitted: (_) => _submit(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        AppButton.filled(
                          label: l10n.signupButton,
                          loading: _submitting,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              l10n.signupHaveAccount,
                              style: AppText.subheadline.copyWith(
                                color: c.secondaryLabel,
                              ),
                            ),
                            AppButton.plain(
                              label: l10n.loginButton,
                              onPressed:
                                  _submitting
                                      ? null
                                      : () => Navigator.of(context).maybePop(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
