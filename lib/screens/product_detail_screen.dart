import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:vngrocery/core/ui/app_feedback.dart';
import 'package:vngrocery/core/widgets/trust_badge.dart';
import 'package:vngrocery/features/cart/controllers/cart_bloc.dart';
import 'package:vngrocery/features/cart/controllers/cart_event.dart';
import 'package:vngrocery/features/products/controllers/product_detail_cubit.dart';
import 'package:vngrocery/features/products/controllers/product_detail_state.dart';
import 'package:vngrocery/features/products/widgets/market_price_chart.dart';
import 'package:vngrocery/features/products/widgets/price_history_chart.dart';
import 'package:vngrocery/features/products/widgets/product_change_log.dart';
import 'package:vngrocery/features/products/widgets/freshness_self_report_sheet.dart';
import 'package:vngrocery/features/products/widgets/product_detail_components.dart';
import 'package:vngrocery/features/products/widgets/product_certifications.dart';
import 'package:vngrocery/features/products/widgets/product_info_blocks.dart';
import 'package:vngrocery/features/products/widgets/product_media_clips.dart';
import 'package:vngrocery/features/products/widgets/scanned_lot_card.dart';
import 'package:vngrocery/data/models.dart';
import 'package:vngrocery/features/products/controllers/product_comments_cubit.dart';
import 'package:vngrocery/features/products/widgets/product_comments.dart';
import 'package:vngrocery/features/engagement/controllers/engagement_cubit.dart';
import 'package:vngrocery/features/engagement/widgets/product_reaction_bar.dart';
import 'package:vngrocery/l10n/app_localizations.dart';
import 'package:vngrocery/routes/app_routes.dart';
import 'package:vngrocery/theme/app_palette.dart';

class ProductDetailScreen extends StatefulWidget {
  final String shopId;
  final String productId;

  /// Set when the buyer got here by scanning a printed crate label.
  final String lotCode;

  /// What the seller pledged for [lotCode]. Null every other way in, and the
  /// page then reads as it always did.
  final PledgeHistoryItem? lot;

  const ProductDetailScreen({
    super.key,
    required this.shopId,
    required this.productId,
    this.lotCode = '',
    this.lot,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late final ProductDetailCubit _productCubit;
  late final EngagementCubit _engagementCubit;

  /// Created once the product is known, because the comment endpoints are
  /// addressed by shop as well as by product.
  ProductCommentsCubit? _commentsCubit;

  @override
  void initState() {
    super.initState();
    _productCubit = ProductDetailCubit()
      ..load(widget.productId, shopId: widget.shopId);
    _engagementCubit = EngagementCubit(
      targetType: 'product',
      targetId: widget.productId,
    )..load();
  }

  @override
  void dispose() {
    _commentsCubit?.close();
    _engagementCubit.close();
    _productCubit.close();
    super.dispose();
  }

  void _ensureComments(Product product) {
    if (_commentsCubit != null) return;
    _commentsCubit = ProductCommentsCubit(
      shopId: product.shopId,
      productId: product.id,
    )..load();
  }

  Future<void> _rateFreshness(Product product) async {
    final filed = await FreshnessSelfReportSheet.show(
      context,
      shopId: product.shopId,
      productId: product.id,
    );
    if (!filed || !mounted) return;
    AppFeedback.showSnackBar(
      context,
      AppLocalizations.of(context).freshnessReportSent,
    );
    await Future.wait([
      _productCubit.load(product.id, shopId: product.shopId),
      if (_commentsCubit != null) _commentsCubit!.load(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _productCubit),
        BlocProvider.value(value: _engagementCubit),
      ],
      child: BlocBuilder<ProductDetailCubit, ProductDetailState>(
        builder: (context, state) {
          final product = state.product;
          if (product == null) {
            return Scaffold(
              backgroundColor: context.palette.appBackground,
              appBar: AppBar(title: Text(l10n.productDetailTitle)),
              body: state.loadFailed
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 44,
                              color: context.palette.textSecondary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.homeLoadFailedTitle,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            FilledButton(
                              onPressed: () => _productCubit.load(
                                widget.productId,
                                shopId: widget.shopId,
                              ),
                              child: Text(l10n.homeRetryAction),
                            ),
                          ],
                        ),
                      ),
                    )
                  : const Center(child: CircularProgressIndicator()),
            );
          }

          return Scaffold(
            backgroundColor: context.palette.appBackground,
            appBar: AppBar(title: Text(l10n.productDetailTitle)),
            body: ListView(
              padding: EdgeInsets.zero,
              children: [
                ProductHeroImage(imageUrls: product.imageUrls),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProductTitleBlock(product: product, shop: state.shop),
                      // Above everything the page says about the product,
                      // because a buyer who scanned a label is asking about
                      // one crate and the rest of this screen answers about
                      // the newest one.
                      if (widget.lot != null) ...[
                        const SizedBox(height: 12),
                        ScannedLotCard(
                          lotCode: widget.lotCode,
                          lot: widget.lot!,
                          onRate: () => _rateFreshness(product),
                        ),
                      ],
                      const SizedBox(height: 12),
                      // Under the title, above the proof: how many people
                      // liked it is a softer signal than the record behind
                      // it, and should not outrank it.
                      const ProductReactionBar(),
                      const SizedBox(height: 12),
                      // Always something. Rendering nothing when the proof was
                      // missing meant a buyer - and an examiner - could not
                      // tell a chain still being anchored from a product with
                      // no record at all, on the screen built to show exactly
                      // that.
                      if (state.hasProof)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: context.palette.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: context.palette.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TrustBadge(
                                proof: state.proof!,
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  Routes.blockchainProof,
                                  arguments: BlockchainProofArgs(
                                    shopId: product.shopId,
                                    pledgeId: state.proof!.pledgeId,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                TrustProofCopy.summary(context, state.proof!),
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.4,
                                  color: context.palette.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    minimumSize: const Size(0, 36),
                                  ),
                                  onPressed: () => Navigator.pushNamed(
                                    context,
                                    Routes.blockchainProof,
                                    arguments: BlockchainProofArgs(
                                      shopId: product.shopId,
                                      pledgeId: state.proof!.pledgeId,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.verified_user_outlined,
                                    size: 16,
                                  ),
                                  label: Text(
                                    Localizations.localeOf(
                                              context,
                                            ).languageCode ==
                                            'en'
                                        ? 'View Blockchain Proof'
                                        : 'Xem bằng chứng Blockchain',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        TrustBadge.absent(loading: state.loadingProof),
                      const SizedBox(height: 16),
                      // The reason a buyer opened this screen while standing at
                      // the stall: check the goods against the record. It leads,
                      // and the cart follows it as the secondary action.
                      const ProductCheckAction(),
                      const SizedBox(height: 12),
                      SizedBox(
                        // Minimum, not fixed: a fixed 52 clipped the label at
                        // the system font scales this app has to survive.
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            context.read<CartBloc>().add(
                              CartAddRequested(product: product),
                            );
                            AppFeedback.showSnackBar(
                              context,
                              l10n.productDetailAddedToCart(product.name),
                              icon: Icons.add_shopping_cart_rounded,
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                          icon: const Icon(Icons.add_shopping_cart),
                          label: Text(l10n.productDetailAddToCart),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // What other buyers found when they did the same check.
                      // It sits above the seller's own claims on purpose.
                      Builder(
                        builder: (context) {
                          _ensureComments(product);
                          return BlocProvider.value(
                            value: _commentsCubit!,
                            child: const ProductComments(),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      // Then what the shop says and what the record shows:
                      // pledge score, prices, and the signed change log.
                      ProductScoreCard(score: product.freshnessScore),
                      // Directly under the pledge score, because that is the
                      // number a buyer is reacting to when they disagree.
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          key: const ValueKey('product_detail.rate_freshness'),
                          onPressed: () => _rateFreshness(product),
                          icon: const Icon(Icons.rate_review_outlined),
                          label: Text(l10n.freshnessReportAction),
                        ),
                      ),
                      // What the seller says about the goods, after the score
                      // and the proof rather than before them: the claims are
                      // the least verifiable thing on this screen.
                      // Certifications before the seller's own spec table:
                      // a label somebody else checked outranks a claim the
                      // seller typed in.
                      if (product.certifications.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        ProductCertifications(
                          certifications: product.certifications,
                        ),
                      ],
                      if (product.specs.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        ProductSpecsTable(specs: product.specs),
                      ],
                      if (product.videos.isNotEmpty ||
                          product.audios.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        ProductMediaClips(
                          videos: product.videos,
                          audios: product.audios,
                        ),
                      ],
                      const SizedBox(height: 16),
                      ProductDescriptionBlocks(
                        blocks: product.descBlocks,
                        fallbackText: product.description,
                      ),
                      if (state.historyFailed && !state.hasHistory) ...[
                        const SizedBox(height: 16),
                        ProductHistoryUnavailable(
                          onRetry: () => _productCubit.loadHistory(),
                        ),
                      ],
                      if (state.hasHistory) ...[
                        const SizedBox(height: 16),
                        PriceHistoryChart(history: state.history!),
                        if (state.history!.market case final market?) ...[
                          const SizedBox(height: 12),
                          MarketPriceChart(
                            market: market,
                            shopHistory: state.history!.priceHistory,
                            shopPrice: product.price.toDouble(),
                            windowDays: state.history!.windowDays,
                          ),
                        ],
                        const SizedBox(height: 12),
                        ProductChangeLog(history: state.history!),
                      ],
                      const SizedBox(height: 24),
                      ProductCounterInfo(product: product),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
