import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';
import '../core/constants/iap_constants.dart';
import '../core/services/iap_config_service.dart';
import '../providers/shop_provider.dart';
import 'app_toast.dart';

class CoinPurchaseSheet {
  static Future<void> show(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _CoinPurchaseSheet(),
    );
  }
}

class _CoinPurchaseSheet extends StatefulWidget {
  const _CoinPurchaseSheet();

  @override
  State<_CoinPurchaseSheet> createState() => _CoinPurchaseSheetState();
}

class _CoinPurchaseSheetState extends State<_CoinPurchaseSheet> {
  ShopProvider? _shop;
  bool _closedAfterPurchase = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shop = context.read<ShopProvider>();
    if (_shop != shop) {
      _shop?.removeListener(_onShopChanged);
      _shop = shop;
      _shop!.addListener(_onShopChanged);
    }
  }

  @override
  void dispose() {
    _shop?.removeListener(_onShopChanged);
    super.dispose();
  }

  void _onShopChanged() {
    if (_closedAfterPurchase || !mounted) return;
    final shop = _shop;
    if (shop == null) return;

    if (!shop.isPurchasing && shop.lastMessage == 'coinsAdded') {
      _closedAfterPurchase = true;
      shop.clearLastMessage();
      Navigator.of(context).pop();
    }
  }

  bool _canPurchase(ShopProvider shop) {
    return !shop.isBillingDisabled && shop.billing.isAvailable && shop.billing.products.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final products = shop.billing.products;
    final canPurchase = _canPurchase(shop);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxListHeight = MediaQuery.sizeOf(context).height * 0.38;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 12, bottomInset + 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.textMuted.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: AppColors.textSecondary, size: 22),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: AppColors.goldButtonGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.star_rounded, color: AppColors.onPrimary, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.t(context, 'buyCoins'),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppStrings.t(context, 'buyCoinsDesc'),
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.3),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.monetization_on_outlined, color: AppColors.gold, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              AppStrings.t(context, 'yourCoins', {'count': shop.coins.toString()}),
                              style: const TextStyle(color: AppColors.gold, fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (canPurchase && !shop.isPurchasing) ...[
                _HotDealPromo(shop: shop),
                const SizedBox(height: 12),
              ],
              if (shop.isPurchasing) ...[
                const SizedBox(height: 20),
                const Center(child: CircularProgressIndicator(color: AppColors.gold)),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    AppStrings.t(context, 'processingPurchase'),
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                ),
              ] else if (shop.isBillingDisabled) ...[
                _InfoPanel(
                  icon: Icons.storefront_outlined,
                  text: AppStrings.t(context, 'billingDisabled'),
                  muted: true,
                ),
              ] else if (shop.configStatus == IapConfigStatus.networkError ||
                  shop.configStatus == IapConfigStatus.timeout) ...[
                _InfoPanel(
                  icon: Icons.wifi_off_outlined,
                  text: shop.configStatus == IapConfigStatus.timeout
                      ? AppStrings.t(context, 'configTimeout')
                      : AppStrings.t(context, 'configNetworkError'),
                  muted: false,
                  accent: AppColors.warning,
                ),
              ] else if (!shop.billing.isAvailable) ...[
                _InfoPanel(
                  icon: Icons.storefront_outlined,
                  text: AppStrings.t(context, 'billingUnavailable'),
                  muted: true,
                ),
              ] else if (products.isEmpty) ...[
                _InfoPanel(
                  icon: Icons.inventory_2_outlined,
                  text: AppStrings.t(context, 'productsNotFound'),
                  muted: true,
                ),
              ] else ...[
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxListHeight),
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: products.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (ctx, i) => _PackTile(product: products[i], index: i),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Text(
                AppStrings.t(context, 'earnCoinsHint'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 11, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HotDealPromo extends StatelessWidget {
  final ShopProvider shop;

  const _HotDealPromo({required this.shop});

  @override
  Widget build(BuildContext context) {
    final hotIndex = shop.weeklyHotDealPackIndex;
    final total = shop.effectiveCoinsForPackIndex(hotIndex);
    final bonus = total - IapConstants.coinPackAmounts[hotIndex];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: AppColors.shopPromoGradient,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.bolt_rounded, color: AppColors.gold, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppStrings.t(context, 'purchasePromoDesc', {
                'pack': shop.weeklyHotDealPackNumber.toString(),
                'coins': total.toString(),
                'bonus': bonus.toString(),
              }),
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 12, height: 1.35),
            ),
          ),
          if (shop.firstPurchaseBonusAvailable)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                AppStrings.t(context, 'firstPurchaseBadge'),
                style: const TextStyle(color: AppColors.gold, fontSize: 9, fontWeight: FontWeight.w800),
              ),
            ),
        ],
      ),
    );
  }
}

class _InfoPanel extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool muted;
  final Color? accent;

  const _InfoPanel({
    required this.icon,
    required this.text,
    this.muted = true,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final color = accent ?? (muted ? AppColors.textMuted : AppColors.textSecondary);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.darkBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: color, fontSize: 13, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

class _PackTile extends StatelessWidget {
  final ProductDetails product;
  final int index;

  const _PackTile({required this.product, required this.index});

  @override
  Widget build(BuildContext context) {
    final shop = context.read<ShopProvider>();
    final packIndex = IapConstants.coinPackIds.indexOf(product.id);
    final base = IapConstants.coinsForProduct(product.id);
    final total = shop.effectiveCoinsForPackIndex(packIndex);
    final bonus = total - base;
    final packNum = packIndex + 1;
    final isHotDeal = packIndex == shop.weeklyHotDealPackIndex;
    final isBestValue = packIndex == IapConstants.bestValuePackIndex;

    return Material(
      color: AppColors.darkBackground,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: shop.isPurchasing ? null : () => _buy(context, shop),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isHotDeal
                  ? AppColors.gold.withValues(alpha: 0.5)
                  : isBestValue
                      ? AppColors.goldLight.withValues(alpha: 0.35)
                      : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.star_rounded, color: AppColors.gold, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          AppStrings.t(context, 'coinPack', {'num': packNum.toString()}),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        if (isHotDeal) _Badge(label: AppStrings.t(context, 'hotDealBadge'), color: AppColors.gold),
                        if (isBestValue) _Badge(label: AppStrings.t(context, 'bestValueBadge'), color: AppColors.goldLight),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppStrings.t(context, 'coinAmountTotal', {'count': total.toString()}),
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                    if (bonus > 0)
                      Text(
                        AppStrings.t(context, 'coinBonusExtra', {
                          'base': base.toString(),
                          'bonus': bonus.toString(),
                        }),
                        style: const TextStyle(color: AppColors.success, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.onPrimary,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: shop.isPurchasing ? null : () => _buy(context, shop),
                child: Text(product.price, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _buy(BuildContext context, ShopProvider shop) async {
    final ok = await shop.buyCoinPack(product);
    if (!context.mounted) return;
    if (ok) {
      AppToast.show(context, title: AppStrings.t(context, 'openingBilling'));
    } else if (shop.lastMessage != null) {
      AppToast.show(context, title: AppStrings.t(context, shop.lastMessage!));
    }
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 9)),
    );
  }
}
