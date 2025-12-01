import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// Product IDs for in-app purchases.
class ProductIds {
  static const String extraTime = 'extra_time';
  static const String shuffle = 'shuffle_pack';
  static const String hint = 'hint_pack';
  static const String colorBomb = 'color_bomb';
  static const String freezeTime = 'freeze_time';
  static const String removeAds = 'remove_ads';
  static const String premiumBundle = 'premium_bundle';
  static const String coins500 = 'coins_500';
  static const String coins1500 = 'coins_1500';
  static const String coins5000 = 'coins_5000';

  static const Set<String> consumables = {
    extraTime,
    shuffle,
    hint,
    colorBomb,
    freezeTime,
    coins500,
    coins1500,
    coins5000,
  };

  static const Set<String> nonConsumables = {removeAds, premiumBundle};

  static Set<String> get all => {...consumables, ...nonConsumables};
}

/// Service for handling in-app purchases.
class IAPService extends ChangeNotifier {
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  List<ProductDetails> _products = [];
  bool _isAvailable = false;
  bool _purchasePending = false;
  String? _purchaseError;

  // User's purchases
  bool _adsRemoved = false;
  bool _hasPremium = false;
  int _coins = 0;

  // Power-up quantities
  int _extraTimeCount = 0;
  int _shuffleCount = 0;
  int _hintCount = 0;
  int _colorBombCount = 0;
  int _freezeTimeCount = 0;

  /// Whether the store is available.
  bool get isAvailable => _isAvailable;

  /// Whether a purchase is pending.
  bool get purchasePending => _purchasePending;

  /// The last purchase error, if any.
  String? get purchaseError => _purchaseError;

  /// Available products.
  List<ProductDetails> get products => _products;

  /// Whether ads are removed.
  bool get adsRemoved => _adsRemoved;

  /// Whether user has premium.
  bool get hasPremium => _hasPremium;

  /// User's coin balance.
  int get coins => _coins;

  /// Power-up counts.
  int get extraTimeCount => _extraTimeCount;
  int get shuffleCount => _shuffleCount;
  int get hintCount => _hintCount;
  int get colorBombCount => _colorBombCount;
  int get freezeTimeCount => _freezeTimeCount;

  /// Initializes the IAP service.
  Future<void> initialize() async {
    _isAvailable = await _inAppPurchase.isAvailable();

    if (!_isAvailable) {
      notifyListeners();
      return;
    }

    // Listen for purchase updates
    _subscription = _inAppPurchase.purchaseStream.listen(
      _onPurchaseUpdated,
      onDone: _onDone,
      onError: _onError,
    );

    // Load products
    await _loadProducts();
    notifyListeners();
  }

  /// Loads available products from the store.
  Future<void> _loadProducts() async {
    final response = await _inAppPurchase.queryProductDetails(ProductIds.all);

    if (response.notFoundIDs.isNotEmpty) {
      debugPrint('Products not found: ${response.notFoundIDs}');
    }

    _products = response.productDetails;
  }

  /// Handles purchase updates.
  void _onPurchaseUpdated(List<PurchaseDetails> purchaseDetailsList) {
    for (final purchase in purchaseDetailsList) {
      _handlePurchase(purchase);
    }
  }

  /// Handles a single purchase.
  Future<void> _handlePurchase(PurchaseDetails purchase) async {
    switch (purchase.status) {
      case PurchaseStatus.pending:
        _purchasePending = true;
        _purchaseError = null;
        break;

      case PurchaseStatus.purchased:
      case PurchaseStatus.restored:
        _purchasePending = false;
        _purchaseError = null;
        await _deliverProduct(purchase);
        break;

      case PurchaseStatus.error:
        _purchasePending = false;
        _purchaseError = purchase.error?.message ?? 'Purchase failed';
        break;

      case PurchaseStatus.canceled:
        _purchasePending = false;
        _purchaseError = null;
        break;
    }

    // Complete the purchase
    if (purchase.pendingCompletePurchase) {
      await _inAppPurchase.completePurchase(purchase);
    }

    notifyListeners();
  }

  /// Delivers the purchased product.
  Future<void> _deliverProduct(PurchaseDetails purchase) async {
    switch (purchase.productID) {
      case ProductIds.extraTime:
        _extraTimeCount += 3;
        break;
      case ProductIds.shuffle:
        _shuffleCount += 5;
        break;
      case ProductIds.hint:
        _hintCount += 10;
        break;
      case ProductIds.colorBomb:
        _colorBombCount += 3;
        break;
      case ProductIds.freezeTime:
        _freezeTimeCount += 3;
        break;
      case ProductIds.removeAds:
        _adsRemoved = true;
        break;
      case ProductIds.premiumBundle:
        _hasPremium = true;
        _adsRemoved = true;
        _extraTimeCount += 10;
        _shuffleCount += 10;
        _hintCount += 20;
        _colorBombCount += 10;
        _freezeTimeCount += 10;
        break;
      case ProductIds.coins500:
        _coins += 500;
        break;
      case ProductIds.coins1500:
        _coins += 1500;
        break;
      case ProductIds.coins5000:
        _coins += 5000;
        break;
    }
  }

  /// Initiates a purchase.
  Future<void> buyProduct(ProductDetails product) async {
    final purchaseParam = PurchaseParam(productDetails: product);

    if (ProductIds.consumables.contains(product.id)) {
      await _inAppPurchase.buyConsumable(purchaseParam: purchaseParam);
    } else {
      await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
    }
  }

  /// Restores previous purchases.
  Future<void> restorePurchases() async {
    await _inAppPurchase.restorePurchases();
  }

  /// Uses a power-up.
  bool usePowerUp(String powerUpId) {
    switch (powerUpId) {
      case ProductIds.extraTime:
        if (_extraTimeCount > 0) {
          _extraTimeCount--;
          notifyListeners();
          return true;
        }
        break;
      case ProductIds.shuffle:
        if (_shuffleCount > 0) {
          _shuffleCount--;
          notifyListeners();
          return true;
        }
        break;
      case ProductIds.hint:
        if (_hintCount > 0) {
          _hintCount--;
          notifyListeners();
          return true;
        }
        break;
      case ProductIds.colorBomb:
        if (_colorBombCount > 0) {
          _colorBombCount--;
          notifyListeners();
          return true;
        }
        break;
      case ProductIds.freezeTime:
        if (_freezeTimeCount > 0) {
          _freezeTimeCount--;
          notifyListeners();
          return true;
        }
        break;
    }
    return false;
  }

  /// Spends coins.
  bool spendCoins(int amount) {
    if (_coins >= amount) {
      _coins -= amount;
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Adds coins.
  void addCoins(int amount) {
    _coins += amount;
    notifyListeners();
  }

  void _onDone() {
    _subscription?.cancel();
  }

  void _onError(dynamic error) {
    _purchaseError = error.toString();
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
