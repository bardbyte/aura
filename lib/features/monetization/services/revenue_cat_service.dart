import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// RevenueCat service for subscription management
class RevenueCatService {
  static const String _apiKeyIos = String.fromEnvironment(
    'REVENUECAT_IOS_KEY',
    defaultValue: 'your_revenuecat_ios_key',
  );

  static const String _apiKeyAndroid = String.fromEnvironment(
    'REVENUECAT_ANDROID_KEY',
    defaultValue: 'your_revenuecat_android_key',
  );

  // Product identifiers
  static const String weeklyProductId = 'aura_weekly_699';
  static const String monthlyProductId = 'aura_monthly_1999';
  static const String yearlyProductId = 'aura_yearly_9999';

  // Entitlement identifier
  static const String premiumEntitlement = 'premium';

  /// Initialize RevenueCat SDK
  static Future<void> initialize() async {
    await Purchases.setLogLevel(LogLevel.debug);

    PurchasesConfiguration configuration;

    if (Platform.isIOS) {
      configuration = PurchasesConfiguration(_apiKeyIos);
    } else {
      configuration = PurchasesConfiguration(_apiKeyAndroid);
    }

    await Purchases.configure(configuration);
  }

  /// Login user to RevenueCat
  static Future<CustomerInfo> login(String userId) async {
    final result = await Purchases.logIn(userId);
    return result.customerInfo;
  }

  /// Logout user from RevenueCat
  static Future<CustomerInfo> logout() async {
    return await Purchases.logOut();
  }

  /// Get current customer info
  static Future<CustomerInfo> getCustomerInfo() async {
    return await Purchases.getCustomerInfo();
  }

  /// Check if user has premium access
  static Future<bool> isPremium() async {
    final customerInfo = await getCustomerInfo();
    return customerInfo.entitlements.all[premiumEntitlement]?.isActive ?? false;
  }

  /// Get available offerings
  static Future<Offerings> getOfferings() async {
    return await Purchases.getOfferings();
  }

  /// Purchase a package
  static Future<CustomerInfo> purchasePackage(Package package) async {
    return await Purchases.purchasePackage(package);
  }

  /// Restore purchases
  static Future<CustomerInfo> restorePurchases() async {
    return await Purchases.restorePurchases();
  }

  /// Get offering by identifier
  static Future<Offering?> getCurrentOffering() async {
    final offerings = await getOfferings();
    return offerings.current;
  }
}

/// Subscription state
class SubscriptionState {
  final bool isPremium;
  final bool isLoading;
  final String? error;
  final CustomerInfo? customerInfo;
  final Offering? currentOffering;

  const SubscriptionState({
    this.isPremium = false,
    this.isLoading = true,
    this.error,
    this.customerInfo,
    this.currentOffering,
  });

  SubscriptionState copyWith({
    bool? isPremium,
    bool? isLoading,
    String? error,
    CustomerInfo? customerInfo,
    Offering? currentOffering,
  }) {
    return SubscriptionState(
      isPremium: isPremium ?? this.isPremium,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      customerInfo: customerInfo ?? this.customerInfo,
      currentOffering: currentOffering ?? this.currentOffering,
    );
  }
}

/// Subscription state notifier
class SubscriptionNotifier extends StateNotifier<SubscriptionState> {
  SubscriptionNotifier() : super(const SubscriptionState()) {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final customerInfo = await RevenueCatService.getCustomerInfo();
      final offering = await RevenueCatService.getCurrentOffering();
      final isPremium = customerInfo.entitlements.all[RevenueCatService.premiumEntitlement]?.isActive ?? false;

      state = state.copyWith(
        isPremium: isPremium,
        isLoading: false,
        customerInfo: customerInfo,
        currentOffering: offering,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<bool> purchasePackage(Package package) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final customerInfo = await RevenueCatService.purchasePackage(package);
      final isPremium = customerInfo.entitlements.all[RevenueCatService.premiumEntitlement]?.isActive ?? false;

      state = state.copyWith(
        isPremium: isPremium,
        isLoading: false,
        customerInfo: customerInfo,
      );

      return isPremium;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<bool> restorePurchases() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final customerInfo = await RevenueCatService.restorePurchases();
      final isPremium = customerInfo.entitlements.all[RevenueCatService.premiumEntitlement]?.isActive ?? false;

      state = state.copyWith(
        isPremium: isPremium,
        isLoading: false,
        customerInfo: customerInfo,
      );

      return isPremium;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<void> refreshStatus() async {
    await _initialize();
  }
}

/// Provider for subscription state
final subscriptionProvider = StateNotifierProvider<SubscriptionNotifier, SubscriptionState>((ref) {
  return SubscriptionNotifier();
});

/// Simple provider to check if user is premium
final isPremiumProvider = Provider<bool>((ref) {
  return ref.watch(subscriptionProvider).isPremium;
});
