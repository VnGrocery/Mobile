import 'package:vngrocery/features/home/category_presenter.dart';

class SellerCreateProductState {
  static const units = ['kg', '500g', 'bó', 'khay', 'con', 'túi', 'hộp'];

  final String category;
  final String unit;
  final bool imageSelected;
  final bool saving;
  final bool saved;

  /// The listing saved, but its photo did not reach IPFS.
  final bool imageFailed;

  const SellerCreateProductState({
    required this.category,
    this.unit = 'kg',
    this.imageSelected = false,
    this.saving = false,
    this.saved = false,
    this.imageFailed = false,
  });

  factory SellerCreateProductState.initial() {
    return SellerCreateProductState(
      category: CategoryPresenter.selectable.first,
      unit: 'kg',
    );
  }

  SellerCreateProductState copyWith({
    String? category,
    String? unit,
    bool? imageSelected,
    bool? saving,
    bool? saved,
    bool? imageFailed,
  }) {
    return SellerCreateProductState(
      category: category ?? this.category,
      unit: unit ?? this.unit,
      imageSelected: imageSelected ?? this.imageSelected,
      saving: saving ?? this.saving,
      saved: saved ?? this.saved,
      imageFailed: imageFailed ?? this.imageFailed,
    );
  }
}
