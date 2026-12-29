import 'package:flutter/painting.dart';

/// The iOS Dynamic Type scale (default "Large" size), set in the brand
/// fonts: El Messiri for titles and IBM Plex Sans Arabic for everything else.
///
/// Letter spacing stays at zero: tracking breaks the joins between Arabic
/// letters. Line heights are a little taller than SF's Latin defaults so
/// Arabic ascenders and dots are not clipped.
abstract final class AppText {
  static const largeTitle = TextStyle(
    fontFamily: 'ElMessiri',
    fontSize: 34,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0,
  );
  static const title1 = TextStyle(
    fontFamily: 'ElMessiri',
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: 0,
  );
  static const title2 = TextStyle(
    fontFamily: 'ElMessiri',
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: 0,
  );
  static const title3 = TextStyle(
    fontFamily: 'ElMessiri',
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0,
  );
  static const headline = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.35,
    letterSpacing: 0,
  );
  static const body = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 17,
    fontWeight: FontWeight.w400,
    height: 1.35,
    letterSpacing: 0,
  );
  static const callout = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.35,
    letterSpacing: 0,
  );
  static const subheadline = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.35,
    letterSpacing: 0,
  );
  static const footnote = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.35,
    letterSpacing: 0,
  );
  static const caption1 = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.3,
    letterSpacing: 0,
  );
  static const caption2 = TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1.3,
    letterSpacing: 0,
  );
}
