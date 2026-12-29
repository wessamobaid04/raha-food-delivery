import 'package:flutter/foundation.dart';

enum StoreCategory { restaurants, cafes, sweets, healthy }

@immutable
class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.photoId,
  });

  final String id;
  final String name;
  final String description;

  /// Price in Syrian pounds.
  final int price;
  final String photoId;
}

@immutable
class MenuSection {
  const MenuSection({required this.title, required this.items});

  final String title;
  final List<MenuItem> items;
}

@immutable
class Store {
  const Store({
    required this.id,
    required this.name,
    required this.category,
    required this.cuisine,
    required this.coverPhotoId,
    required this.rating,
    required this.ratingCount,
    required this.deliveryMinutesMin,
    required this.deliveryMinutesMax,
    required this.deliveryFee,
    required this.minimumOrder,
    required this.sections,
  });

  final String id;
  final String name;
  final StoreCategory category;

  /// Short description of what the store serves, e.g. "برجر · وجبات سريعة".
  final String cuisine;
  final String coverPhotoId;
  final double rating;
  final int ratingCount;
  final int deliveryMinutesMin;
  final int deliveryMinutesMax;

  /// Delivery fee in Syrian pounds; zero means free delivery.
  final int deliveryFee;
  final int minimumOrder;
  final List<MenuSection> sections;

  Iterable<MenuItem> get items => sections.expand((s) => s.items);

  MenuItem? itemById(String id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }
}

@immutable
class Offer {
  const Offer({
    required this.title,
    required this.storeId,
    required this.photoId,
  });

  final String title;
  final String storeId;
  final String photoId;
}
