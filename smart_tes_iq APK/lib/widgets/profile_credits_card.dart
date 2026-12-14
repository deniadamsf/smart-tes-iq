import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Kartu Saldo Kredit & Pemulihan Pembelian di layar Profil.
/// Menampilkan saldo IQ PRO, Wartegg, dan EQ/SQ serta tombol untuk memeriksa
/// pembelian Google Play yang tertunda sekaligus sinkronisasi akun.
class ProfileCreditsCard extends StatelessWidget {
  final int iqProCredits;
  final int warteggCredits;
  final int eqSqCredits;
  final bool isRestoring;
  final VoidCallback onRestorePressed;

  const ProfileCreditsCard({
    super.key,
    required this.iqProCredits,
    required this.warteggCredits,
    required this.eqSqCredits,
    required this.isRestoring,
    required this.onRestorePressed,
  });

  static const Color _oxfordNavy = Color(0xFF0A1D37);
  static const Color _royalBlue = Color(0xFF0D47A1);
  static const Color _antiqueGold = Color(0xFFB68D40);
  static const Color _champagneGold = Color(0xFFE8CE88);
  static const Color _borderColor = Color(0xFFE2E8F0);
  static const Color _mutedSlate = Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    final unit = 'iap.profile_credit_unit'.tr();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _oxfordNavy,
                    border: Border.all(color: _antiqueGold, width: 1.2),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_rounded,
                    color: _champagneGold,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'iap.profile_wallet_title'.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: _oxfordNavy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'iap.profile_wallet_subtitle'.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: _mutedSlate,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: _borderColor),
          Container(
            color: const Color(0xFFF8FAFC),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
            child: Row(
              children: [
                Expanded(
                  child: _CreditBalanceCell(
                    label: 'IQ PRO',
                    count: iqProCredits,
                    unit: unit,
                    valueColor: _royalBlue,
                  ),
                ),
                Container(width: 1, height: 38, color: _borderColor),
                Expanded(
                  child: _CreditBalanceCell(
                    label: 'WARTEGG',
                    count: warteggCredits,
                    unit: unit,
                    valueColor: _oxfordNavy,
                  ),
                ),
                Container(width: 1, height: 38, color: _borderColor),
                Expanded(
                  child: _CreditBalanceCell(
                    label: 'EQ / SQ',
                    count: eqSqCredits,
                    unit: unit,
                    valueColor: _oxfordNavy,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: _borderColor),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'iap.profile_restore_hint'.tr(),
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF475569),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    onPressed: isRestoring ? null : onRestorePressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _oxfordNavy,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: _oxfordNavy.withValues(alpha: 0.72),
                      disabledForegroundColor: Colors.white70,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: isRestoring
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: _champagneGold,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  'iap.msg_checking_pending'.tr(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.restore_rounded,
                                size: 19,
                                color: _champagneGold,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'iap.btn_restore_profile'.tr(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CreditBalanceCell extends StatelessWidget {
  final String label;
  final int count;
  final String unit;
  final Color valueColor;

  const _CreditBalanceCell({
    required this.label,
    required this.count,
    required this.unit,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          '$count',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: valueColor,
            height: 1.08,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          unit,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10.5,
            color: Color(0xFF64748B),
          ),
        ),
      ],
    );
  }
}
