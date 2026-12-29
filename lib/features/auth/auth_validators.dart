import '../../data/services/auth_api.dart';
import '../../l10n/l10n.dart';

/// Form validators shared by sign-in and sign-up. Each returns a localized
/// message, or null when the value is valid.
class AuthValidators {
  const AuthValidators(this._l10n);

  final AppLocalizations _l10n;

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  String? name(String? value) {
    if (value == null || value.trim().length < 2) {
      return _l10n.validationNameRequired;
    }
    return null;
  }

  String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return _l10n.validationEmailRequired;
    if (!_email.hasMatch(text)) return _l10n.validationEmailInvalid;
    return null;
  }

  /// Like [email], but an empty value is fine.
  String? optionalEmail(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return email(value);
  }

  /// Checks the number typed next to the country code. National numbers are
  /// between 6 and 12 digits once the leading zero is dropped.
  String? phone(String? value) {
    final digits = nationalDigits(value ?? '');
    if (digits.length < 6 || digits.length > 12) {
      return _l10n.validationPhoneInvalid;
    }
    return null;
  }

  String? password(String? value) {
    if (value == null || value.isEmpty) return _l10n.validationPasswordRequired;
    if (value.length < 6) return _l10n.validationPasswordShort;
    return null;
  }

  String? Function(String?) confirmPassword(String Function() original) {
    return (value) {
      if (value == null || value.isEmpty) {
        return _l10n.validationPasswordRequired;
      }
      if (value != original()) return _l10n.validationPasswordMismatch;
      return null;
    };
  }

  /// Keeps only the digits of what was typed, converting Arabic-Indic and
  /// Persian digits to ASCII, and drops leading zeros: `٠٩١ ٢٣٤-٥٦٧٨`
  /// becomes `912345678`.
  static String nationalDigits(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= 0x30 && rune <= 0x39) {
        buffer.writeCharCode(rune);
      } else if (rune >= 0x0660 && rune <= 0x0669) {
        buffer.writeCharCode(0x30 + rune - 0x0660);
      } else if (rune >= 0x06F0 && rune <= 0x06F9) {
        buffer.writeCharCode(0x30 + rune - 0x06F0);
      }
    }
    return buffer.toString().replaceFirst(RegExp('^0+'), '');
  }

  /// Joins a country calling code and a typed number into international
  /// format: (`963`, `0912 345 678`) becomes `+963912345678`.
  static String internationalPhone(String callingCode, String input) {
    var digits = nationalDigits(input);
    // Someone may type the full number, country code included.
    if (digits.startsWith(callingCode) &&
        digits.length - callingCode.length >= 6 &&
        digits.length > 10) {
      digits = digits.substring(callingCode.length);
    }
    return '+$callingCode$digits';
  }
}

/// Maps an API failure to a message for the person.
String authErrorMessage(AppLocalizations l10n, Object error) {
  if (error is! ApiException) return l10n.errorUnexpected;
  final byCode = switch (error.code) {
    'phone_taken' => l10n.errorPhoneTaken,
    'email_taken' => l10n.errorEmailTaken,
    'rate_limited' => l10n.errorTooManyAttempts,
    'invalid_phone' => l10n.validationPhoneInvalid,
    'invalid_credentials' => l10n.errorInvalidCredentials,
    _ => null,
  };
  if (byCode != null) return byCode;
  return switch (error.kind) {
    ApiErrorKind.network => l10n.errorNetwork,
    ApiErrorKind.timeout => l10n.errorTimeout,
    ApiErrorKind.invalidCredentials => l10n.errorInvalidCredentials,
    ApiErrorKind.server => error.serverMessage ?? l10n.errorUnexpected,
  };
}
