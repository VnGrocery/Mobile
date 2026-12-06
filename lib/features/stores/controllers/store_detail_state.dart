import 'package:vngrocery/data/models.dart';

class StoreDetailState {
  final Shop? shop;
  final List<Product> products;
  final List<Review> reviews;
  final bool loading;
  final bool loadFailed;

  const StoreDetailState({
    this.shop,
    this.products = const [],
    this.reviews = const [],
    this.loading = true,
    this.loadFailed = false,
  });

  bool get hasShop => shop != null;

  Product? get latestProduct => products.isEmpty ? null : products.first;
}
