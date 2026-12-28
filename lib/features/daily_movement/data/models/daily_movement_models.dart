// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/app_locale_key.dart';

/// Action triggered from the quick actions row.
enum QuickActionType { receiptVoucher, paymentVoucher, journalEntry }

class QuickActionData {
  final QuickActionType type;
  final String titleKey;
  final IconData icon;
  final ErpAccent accent;

  const QuickActionData({
    required this.type,
    required this.titleKey,
    required this.icon,
    required this.accent,
  });
}

class BankAccountData {
  final String id;
  final String nameKey;
  final String accountNumber;
  final String initial;
  final String initialEn;
  final ErpAccent accent;

  const BankAccountData({
    required this.id,
    required this.nameKey,
    required this.accountNumber,
    required this.initial,
    required this.initialEn,
    required this.accent,
  });
}

/// Mock UI data for the Daily Movement screen.
class DailyMovementData {
  final List<QuickActionData> quickActions;
  final List<BankAccountData> bankAccounts;
  final int bankCount;

  const DailyMovementData({
    required this.quickActions,
    required this.bankAccounts,
    required this.bankCount,
  });

  static const DailyMovementData mock = DailyMovementData(
    quickActions: [
      QuickActionData(
        type: QuickActionType.receiptVoucher,
        titleKey: AppLocaleKey.erpReceiptVoucher,
        icon: Icons.south_west_rounded,
        accent: ErpAccent.green,
      ),
      QuickActionData(
        type: QuickActionType.paymentVoucher,
        titleKey: AppLocaleKey.erpPaymentVoucher,
        icon: Icons.north_east_rounded,
        accent: ErpAccent.amber,
      ),
      QuickActionData(
        type: QuickActionType.journalEntry,
        titleKey: AppLocaleKey.erpJournalEntry,
        icon: Icons.menu_book_rounded,
        accent: ErpAccent.primary,
      ),
    ],
    bankAccounts: [
      BankAccountData(
        id: 'saad_rajhi',
        nameKey: AppLocaleKey.erpBankSaadRajhi,
        accountNumber: '110103',
        initial: 'س',
        initialEn: 'S',
        accent: ErpAccent.primary,
      ),
      BankAccountData(
        id: 'alahli_humaid',
        nameKey: AppLocaleKey.erpBankAlAhliHumaid,
        accountNumber: '110101',
        initial: 'ا',
        initialEn: 'A',
        accent: ErpAccent.green,
      ),
    ],
    bankCount: 9,
  );
}
