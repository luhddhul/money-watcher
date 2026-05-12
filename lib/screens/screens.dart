import 'dart:convert';
import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:money_watcher/l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../services/backup_service.dart';
import '../services/file_helper.dart' as file_helper;
import '../services/share_helper.dart' as share_helper;
import '../theme/app_theme.dart';

String _backupImportFailureMessage(AppLocalizations l10n, BackupImportFailure f) {
  return switch (f) {
    BackupImportFailure.emptyFile => l10n.backupImportErrorEmpty,
    BackupImportFailure.invalidJson => l10n.backupImportErrorInvalidJson,
    BackupImportFailure.notOurBackup => l10n.backupImportErrorNotOurFile,
    BackupImportFailure.corruptData => l10n.backupImportErrorCorrupt,
  };
}

// ─── Main Screen ──────────────────────────────────────────────────────────────

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final provider = context.watch<AppProvider>();

    if (provider.pendingOnlineNotification) {
      provider.clearOnlineNotification();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.backupOnlineBanner),
            backgroundColor: const Color(0xFF4ADE80),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: l10n.backupExport,
              textColor: Colors.white,
              onPressed: () => _showBackupSheet(context),
            ),
          ),
        );
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            tooltip: l10n.backupTooltip,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  provider.isOnline ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
                  color: provider.isOnline
                      ? (provider.hasPendingBackup ? const Color(0xFFFB923C) : const Color(0xFF4ADE80))
                      : const Color(0xFFF87171),
                ),
                if (provider.hasPendingBackup)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFB923C),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () => _showBackupSheet(context),
          ),
          IconButton(
            tooltip: isAr ? l10n.switchToEnglishTooltip : l10n.switchToArabicTooltip,
            icon: const Icon(Icons.translate_rounded),
            onPressed: () => context.read<AppProvider>().toggleLocale(),
          ),
          IconButton(
            tooltip: dark ? l10n.lightModeTooltip : l10n.darkModeTooltip,
            icon: Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: () => context.read<AppProvider>().toggleTheme(),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!provider.isOnline)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: const Color(0xFFF87171).withValues(alpha: 0.15),
              child: Row(
                children: [
                  const Icon(Icons.cloud_off_rounded, size: 16, color: Color(0xFFF87171)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.backupOfflineBanner,
                      style: const TextStyle(fontSize: 12, color: Color(0xFFF87171), fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: tab == 0 ? const DashboardScreen() : const AccountsScreen(),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.bar_chart_rounded), label: l10n.navOverview),
          NavigationDestination(
              icon: const Icon(Icons.account_balance_wallet_rounded), label: l10n.navAccounts),
        ],
      ),
    );
  }

  void _showBackupSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.appCard,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const BackupSheet(),
    );
  }
}

// ─── Backup Sheet ─────────────────────────────────────────────────────────────

class BackupSheet extends StatelessWidget {
  const BackupSheet({super.key});

  String _timeAgo(BuildContext context, DateTime? dt) {
    final l10n = AppLocalizations.of(context)!;
    if (dt == null) return l10n.backupNever;
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return l10n.backupJustNow;
    if (diff.inMinutes < 60) return l10n.backupMinutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return l10n.backupHoursAgo(diff.inHours);
    return l10n.backupDaysAgo(diff.inDays);
  }

  Future<void> _exportBackup(BuildContext context, AppProvider p) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final json = p.generateBackupJson();
      final bytes = utf8.encode(json);
      final now = DateTime.now();
      final fileName =
          'money_watcher_backup_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}.json';
      await file_helper.downloadBackupFile(fileName, bytes);
      await p.markBackupExported();
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.backupExportSuccess),
            backgroundColor: const Color(0xFF4ADE80),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      // User cancelled the save dialog
    }
  }

  Future<void> _shareBackup(BuildContext context, AppProvider p) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final json = p.generateBackupJson();
      final bytes = utf8.encode(json);
      final now = DateTime.now();
      final fileName =
          'money_watcher_backup_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}.json';
      final shared = await share_helper.shareBackupFile(fileName, bytes);
      if (shared) {
        await p.markBackupExported();
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.backupShareSuccess),
              backgroundColor: const Color(0xFF4ADE80),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (_) {}
  }

  Future<void> _importBackup(BuildContext context, AppProvider p) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dCtx) {
        final dL10n = AppLocalizations.of(dCtx)!;
        return AlertDialog(
          backgroundColor: Theme.of(dCtx).colorScheme.surface,
          title: Text(dL10n.backupImportWarningTitle,
              style: TextStyle(color: Theme.of(dCtx).colorScheme.onSurface)),
          content: Text(dL10n.backupImportWarningBody,
              style: TextStyle(
                  color: Theme.of(dCtx).colorScheme.onSurface.withValues(alpha: 0.85))),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dCtx, false),
                child: Text(dL10n.cancel)),
            TextButton(
              onPressed: () => Navigator.pop(dCtx, true),
              child: Text(dL10n.backupImportConfirm,
                  style: const TextStyle(color: kAppPrimary, fontWeight: FontWeight.w700)),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (result == null || result.files.single.bytes == null) return;
      final json = utf8.decode(result.files.single.bytes!);
      final importError = await p.importBackup(json);
      if (!context.mounted) return;
      if (importError != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_backupImportFailureMessage(l10n, importError)),
            backgroundColor: const Color(0xFFF87171),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.backupImportSuccess(
              p.accounts.length, p.transactions.length)),
          backgroundColor: const Color(0xFF4ADE80),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.backupImportError),
            backgroundColor: const Color(0xFFF87171),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Consumer<AppProvider>(builder: (ctx, p, _) {
      final online = p.isOnline;
      return Padding(
        padding: EdgeInsets.fromLTRB(
            20, 16, 20, 20 + MediaQuery.of(ctx).viewPadding.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: ctx.appTextFaint,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.backupTitle,
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: ctx.appTextPrimary)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ctx.appInputFill,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ctx.appBorder),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: online
                              ? const Color(0xFF4ADE80)
                              : const Color(0xFFF87171),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        online ? l10n.backupOnline : l10n.backupOffline,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: online
                              ? const Color(0xFF4ADE80)
                              : const Color(0xFFF87171),
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        online
                            ? Icons.cloud_done_rounded
                            : Icons.cloud_off_rounded,
                        size: 20,
                        color: online
                            ? const Color(0xFF4ADE80)
                            : const Color(0xFFF87171),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _infoRow(ctx, l10n.backupLastAutoBackup,
                      _timeAgo(context, p.lastAutoBackupTime)),
                  const SizedBox(height: 6),
                  _infoRow(ctx, l10n.backupLastExport,
                      _timeAgo(context, p.lastExportTime)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: p.hasPendingBackup
                              ? const Color(0xFFFB923C).withValues(alpha: 0.12)
                              : const Color(0xFF4ADE80).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              p.hasPendingBackup
                                  ? Icons.sync_rounded
                                  : Icons.check_circle_rounded,
                              size: 14,
                              color: p.hasPendingBackup
                                  ? const Color(0xFFFB923C)
                                  : const Color(0xFF4ADE80),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              p.hasPendingBackup
                                  ? l10n.backupPending
                                  : l10n.backupUpToDate,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: p.hasPendingBackup
                                    ? const Color(0xFFFB923C)
                                    : const Color(0xFF4ADE80),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.shield_rounded,
                          size: 13, color: ctx.appTextFaint),
                      const SizedBox(width: 6),
                      Text(
                        l10n.backupSlotInfo,
                        style: TextStyle(
                            fontSize: 11, color: ctx.appTextFaint),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kAppPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.upload_rounded, size: 20),
                    label: Text(l10n.backupExport,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    onPressed: () => _exportBackup(context, p),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: kAppPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: kAppPrimary),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.download_rounded, size: 20),
                    label: Text(l10n.backupImport,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    onPressed: () => _importBackup(context, p),
                  ),
                ),
              ],
            ),
            if (share_helper.canShareFiles) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4ADE80),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.share_rounded, size: 20),
                  label: Text(l10n.backupShare,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  onPressed: () => _shareBackup(context, p),
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _infoRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(fontSize: 12, color: context.appTextMuted)),
        Text(value,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: context.appTextPrimary)),
      ],
    );
  }
}

Account _placeholderAccount() =>
    Account(id: '', name: '?', type: 'expenses', balance: 0, lastUpdated: DateTime.fromMillisecondsSinceEpoch(0));

String? _accountName(List<Account> accounts, String? id) {
  if (id == null) return null;
  for (final a in accounts) {
    if (a.id == id) return a.name;
  }
  return null;
}

Widget _debtSummaryLine(BuildContext context, String label, double amount, Color valueColor) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
            child: Text(label,
                style: TextStyle(fontSize: 13, color: context.appTextSecondary))),
        Text(fmtNum(context, amount),
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: valueColor)),
      ],
    ),
  );
}

Widget _othersMiniLine(BuildContext context, String label, double value) {
  return Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: context.appTextMuted)),
        Text(fmtNum(context, value),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: context.appTextPrimary)),
      ],
    ),
  );
}

Widget _othersDetailRow(BuildContext context, String label, double value, Color valueColor) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Expanded(child: Text(label, style: TextStyle(fontSize: 13, color: context.appTextSecondary))),
      Text(fmtNum(context, value),
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: valueColor)),
    ],
  );
}

void showRenameAccountDialog(BuildContext context, Account acc, AppProvider p) {
  final c = TextEditingController(text: acc.name);
  String? errorMsg;
  showDialog<void>(
    context: context,
    builder: (dCtx) {
      final dL10n = AppLocalizations.of(dCtx)!;
      return StatefulBuilder(
        builder: (ctx, setSt) {
          return AlertDialog(
            backgroundColor: Theme.of(dCtx).colorScheme.surface,
            title: Text(dL10n.renameAccountTitle, style: TextStyle(color: Theme.of(dCtx).colorScheme.onSurface)),
            content: TextField(
              controller: c,
              autofocus: true,
              style: TextStyle(color: Theme.of(dCtx).colorScheme.onSurface),
              onChanged: (_) => setSt(() => errorMsg = null),
              decoration: InputDecoration(
                labelText: dL10n.accountNameHint,
                labelStyle: TextStyle(color: Theme.of(dCtx).colorScheme.onSurface.withValues(alpha: 0.7)),
                errorText: errorMsg,
                errorStyle: TextStyle(fontSize: 11, color: Theme.of(dCtx).colorScheme.error),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dCtx), child: Text(dL10n.cancel)),
              TextButton(
                onPressed: () {
                  final t = c.text.trim();
                  if (t.isEmpty) {
                    setSt(() => errorMsg = dL10n.validationAccountNameRequired);
                    return;
                  }
                  p.renameAccount(acc.id, t);
                  Navigator.pop(dCtx);
                },
                child: Text(dL10n.save),
              ),
            ],
          );
        },
      );
    },
  ).then((_) => c.dispose());
}

void showResetBalanceDialog(BuildContext context, Account acc, AppProvider p) {
  final c = TextEditingController(text: acc.balance.toStringAsFixed(2));
  String? errorMsg;
  showDialog<void>(
    context: context,
    builder: (dCtx) {
      final dL10n = AppLocalizations.of(dCtx)!;
      return StatefulBuilder(
        builder: (ctx, setSt) {
          return AlertDialog(
            backgroundColor: Theme.of(dCtx).colorScheme.surface,
            title: Text(dL10n.resetBalanceTitle, style: TextStyle(color: Theme.of(dCtx).colorScheme.onSurface)),
            content: TextField(
              controller: c,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              style: TextStyle(color: Theme.of(dCtx).colorScheme.onSurface),
              onChanged: (_) => setSt(() => errorMsg = null),
              decoration: InputDecoration(
                labelText: dL10n.resetBalanceHint,
                labelStyle: TextStyle(color: Theme.of(dCtx).colorScheme.onSurface.withValues(alpha: 0.7)),
                errorText: errorMsg,
                errorStyle: TextStyle(fontSize: 11, color: Theme.of(dCtx).colorScheme.error),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dCtx), child: Text(dL10n.cancel)),
              TextButton(
                onPressed: () {
                  final v = double.tryParse(c.text.trim().replaceAll(',', ''));
                  if (v == null) {
                    setSt(() => errorMsg = dL10n.validationNumberInvalid);
                    return;
                  }
                  p.resetAccountBalance(acc.id, v);
                  Navigator.pop(dCtx);
                },
                child: Text(dL10n.resetBalanceApply),
              ),
            ],
          );
        },
      );
    },
  );
}

String _debtRecordModeLabel(AppLocalizations l10n, String mode) {
  switch (mode) {
    case 'add':
      return l10n.debtRecordModeAdd;
    case 'subtract':
      return l10n.debtRecordModeSubtract;
    default:
      return l10n.debtRecordModeSet;
  }
}

void showDebtRecordDetail(BuildContext context, DebtRecord r, String accountName) {
  final l10n = AppLocalizations.of(context)!;
  final dateStr = fmtTxnDateLong(context, r.date);
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.appCard,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + MediaQuery.of(ctx).viewPadding.bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: ctx.appTextFaint,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(l10n.debtRecordDetailTitle,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: kAppPrimary)),
            const SizedBox(height: 16),
            _detailRow(ctx, l10n.fieldAccount, accountName),
            const SizedBox(height: 8),
            _detailRow(ctx, l10n.fieldDate, dateStr),
            const SizedBox(height: 8),
            _detailRow(ctx, l10n.debtRecordFieldMode, _debtRecordModeLabel(l10n, r.mode)),
            const SizedBox(height: 8),
            _detailRow(
                ctx,
                l10n.debtRecordFieldIOwe,
                l10n.debtRecordArrow(fmtNum(ctx, r.prevIOwe), fmtNum(ctx, r.newIOwe))),
            const SizedBox(height: 8),
            _detailRow(
                ctx,
                l10n.debtRecordFieldTheyOwe,
                l10n.debtRecordArrow(fmtNum(ctx, r.prevTheyOwe), fmtNum(ctx, r.newTheyOwe))),
            const SizedBox(height: 20),
            Text(l10n.noteLabel,
                style: TextStyle(fontSize: 11, color: ctx.appTextMuted, letterSpacing: 0.5)),
            const SizedBox(height: 6),
            Text(
              r.note.isEmpty ? l10n.noNoteAdded : displayTxnNote(ctx, r.note),
              style: TextStyle(
                fontSize: 15,
                height: 1.35,
                color: r.note.isEmpty ? ctx.appTextFaint : ctx.appTextPrimary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class DebtRecordTile extends StatelessWidget {
  final DebtRecord record;
  final String accountName;
  final bool showAccountSubtitle;
  final VoidCallback? onDelete;
  const DebtRecordTile({
    super.key,
    required this.record,
    required this.accountName,
    this.showAccountSubtitle = true,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = record.note.trim().isEmpty ? l10n.debtRecordUntitled : displayTxnNote(context, record.note);
    final dateStr = fmtTxnDateShort(context, record.date);
    final modeLabel = _debtRecordModeLabel(l10n, record.mode);
    final iLine = l10n.debtRecordArrow(fmtNum(context, record.prevIOwe), fmtNum(context, record.newIOwe));
    final tLine =
        l10n.debtRecordArrow(fmtNum(context, record.prevTheyOwe), fmtNum(context, record.newTheyOwe));

    return Material(
      color: context.appCard,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => showDebtRecordDetail(context, record, accountName),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: context.appTextPrimary)),
                  if (showAccountSubtitle) ...[
                    const SizedBox(height: 3),
                    Text(accountName, style: TextStyle(fontSize: 11, color: context.appTextMuted)),
                  ],
                  const SizedBox(height: 3),
                  Text(dateStr, style: TextStyle(fontSize: 10, color: context.appTextMuted)),
                  const SizedBox(height: 4),
                  Text('${l10n.othersIOwe}: $iLine',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10, color: context.appTextMuted)),
                  Text('${l10n.othersTheyOwe}: $tLine',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10, color: context.appTextMuted)),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 2),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: kAppPrimary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(modeLabel,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: kAppPrimary)),
                ),
              ),
              if (onDelete != null)
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  icon: Icon(Icons.delete_outline, size: 18, color: context.appTextFaint),
                  onPressed: onDelete,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class CombinedRecordsPanel extends StatefulWidget {
  /// When null, dashboard: recent transactions and recent debt across accounts.
  final String? accountId;
  final bool expandList;
  const CombinedRecordsPanel({super.key, this.accountId, this.expandList = false});

  @override
  State<CombinedRecordsPanel> createState() => _CombinedRecordsPanelState();
}

class _CombinedRecordsPanelState extends State<CombinedRecordsPanel> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (ctx, p, _) {
      final l10n = AppLocalizations.of(ctx)!;
      final scoped = widget.accountId != null;
      final debtList =
          scoped ? p.debtRecordsForAccount(widget.accountId!) : p.recentDebtRecords;
      final txnList = scoped ? p.transactionsForAccount(widget.accountId!) : p.recentTransactions;

      Widget tabChip(String label, int index) {
        final sel = _tab == index;
        return Expanded(
          child: Material(
            color: sel ? kAppPrimary.withValues(alpha: 0.2) : context.appCard,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              onTap: () => setState(() => _tab = index),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: sel ? kAppPrimary : context.appBorder, width: sel ? 1.5 : 1),
                ),
                alignment: Alignment.center,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                    color: sel ? kAppPrimary : context.appTextSecondary,
                  ),
                ),
              ),
            ),
          ),
        );
      }

      Widget debtBody() {
        if (debtList.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              child: Text(l10n.noDebtRecordsYet, textAlign: TextAlign.center, style: TextStyle(color: context.appTextFaint)),
            ),
          );
        }
        if (widget.expandList) {
          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: debtList.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (c, i) {
              final d = debtList[i];
              final acc = p.accounts.firstWhere((a) => a.id == d.accountId, orElse: _placeholderAccount);
              return DebtRecordTile(
                record: d,
                accountName: acc.name,
                showAccountSubtitle: !scoped,
                onDelete: scoped
                    ? () => showDialog<void>(
                          context: context,
                          builder: (dCtx) {
                            final dL10n = AppLocalizations.of(dCtx)!;
                            return AlertDialog(
                              backgroundColor: Theme.of(dCtx).colorScheme.surface,
                              title: Text(dL10n.deleteDebtRecordTitle,
                                  style: TextStyle(color: Theme.of(dCtx).colorScheme.onSurface)),
                              content: Text(dL10n.deleteDebtRecordBody,
                                  style: TextStyle(
                                      color: Theme.of(dCtx).colorScheme.onSurface.withValues(alpha: 0.85))),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(dCtx), child: Text(dL10n.cancel)),
                                TextButton(
                                  onPressed: () {
                                    p.deleteDebtRecord(d.id);
                                    Navigator.pop(dCtx);
                                  },
                                  child: Text(dL10n.delete, style: const TextStyle(color: Colors.redAccent)),
                                ),
                              ],
                            );
                          },
                        )
                    : null,
              );
            },
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: debtList.map((d) {
            final acc = p.accounts.firstWhere((a) => a.id == d.accountId, orElse: _placeholderAccount);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: DebtRecordTile(
                record: d,
                accountName: acc.name,
                showAccountSubtitle: true,
                onDelete: null,
              ),
            );
          }).toList(),
        );
      }

      Widget txnBody() {
        if (txnList.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              child: Text(l10n.noTransactionsYet, textAlign: TextAlign.center, style: TextStyle(color: context.appTextFaint)),
            ),
          );
        }
        if (widget.expandList) {
          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: txnList.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (c, i) {
              final t = txnList[i];
              final acc = p.accounts.firstWhere((a) => a.id == t.accountId, orElse: _placeholderAccount);
              return TxnTile(
                txn: t,
                subtitle: acc.name,
                linkedAccountName: _accountName(p.accounts, t.linkedAccountId),
                onDelete: scoped
                    ? () => showDialog<void>(
                          context: context,
                          builder: (dCtx) {
                            final dL10n = AppLocalizations.of(dCtx)!;
                            return AlertDialog(
                              backgroundColor: Theme.of(dCtx).colorScheme.surface,
                              title: Text(dL10n.deleteTransactionTitle,
                                  style: TextStyle(color: Theme.of(dCtx).colorScheme.onSurface)),
                              content: Text(dL10n.deleteTransactionBody,
                                  style: TextStyle(
                                      color: Theme.of(dCtx).colorScheme.onSurface.withValues(alpha: 0.85))),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(dCtx), child: Text(dL10n.cancel)),
                                TextButton(
                                  onPressed: () {
                                    p.deleteTransaction(t.id);
                                    Navigator.pop(dCtx);
                                  },
                                  child: Text(dL10n.delete, style: const TextStyle(color: Colors.redAccent)),
                                ),
                              ],
                            );
                          },
                        )
                    : null,
              );
            },
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: txnList.map((t) {
            final acc = p.accounts.firstWhere((a) => a.id == t.accountId, orElse: _placeholderAccount);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TxnTile(
                txn: t,
                subtitle: acc.name,
                linkedAccountName: _accountName(p.accounts, t.linkedAccountId),
                onDelete: null,
              ),
            );
          }).toList(),
        );
      }

      final core = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            tabChip(l10n.debtRecordsTab, 0),
            const SizedBox(width: 8),
            tabChip(l10n.transactionRecordsTab, 1),
          ]),
          const SizedBox(height: 10),
          if (widget.expandList) Expanded(child: _tab == 0 ? debtBody() : txnBody()) else (_tab == 0 ? debtBody() : txnBody()),
        ],
      );

      return core;
    });
  }
}

// ─── Dashboard Screen ─────────────────────────────────────────────────────────

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (ctx, p, _) {
      final l10n = AppLocalizations.of(ctx)!;
      final surplusesDeficits = p.surplusesDeficits;
      return SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7C6CF0), Color(0xFF5A4FCF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(children: [
                Text(l10n.surplusesDeficitsTitle,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 11, letterSpacing: 1.5)),
                const SizedBox(height: 8),
                Text(
                  '${surplusesDeficits < 0 ? '-' : ''} ${fmtNum(ctx, surplusesDeficits.abs())}',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: surplusesDeficits >= 0 ? const Color(0xFF4ADE80) : const Color(0xFFF87171),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            Row(children: [
              MiniCard(label: l10n.availableMoney, amount: p.availableMoney, color: const Color(0xFF7C6CF0)),
              const SizedBox(width: 10),
              MiniCard(label: l10n.othersHoldings, amount: p.othersHoldingsTotal, color: const Color(0xFFFB923C)),
            ]),
            const SizedBox(height: 8),
            _debtSummaryLine(ctx, l10n.totalIOweThem, p.totalIOweThem, const Color(0xFFF87171)),
            const SizedBox(height: 6),
            _debtSummaryLine(ctx, l10n.totalTheyOweMe, p.totalTheyOweMe, const Color(0xFF4ADE80)),
            const SizedBox(height: 10),
            SummaryRow(label: l10n.myExpenses, value: p.expensesTotal),
            const SizedBox(height: 8),
            SummaryRow(label: l10n.totalSurplusesDeficits, value: p.totalSurplusesDeficits, highlight: true),
            const SizedBox(height: 16),
            const CombinedRecordsPanel(accountId: null, expandList: false),
          ],
        ),
      );
    });
  }
}

// ─── Accounts Screen ──────────────────────────────────────────────────────────

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({super.key});

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  final _searchCtl = TextEditingController();

  @override
  void dispose() {
    _searchCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (ctx, p, _) {
      final l10n = AppLocalizations.of(ctx)!;
      final q = _searchCtl.text.trim().toLowerCase();
      final filtered = q.isEmpty
          ? [...p.accounts]
          : p.accounts.where((a) => a.name.toLowerCase().contains(q)).toList();
      filtered.sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));

      return SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.myAccounts,
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold, color: context.appTextPrimary)),
                ElevatedButton.icon(
                  onPressed: () => showAddAccountSheet(context),
                  icon: const Icon(Icons.add, size: 16),
                  label: Text(l10n.newButton, style: const TextStyle(fontSize: 13)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kAppPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _searchCtl,
              onChanged: (_) => setState(() {}),
              style: TextStyle(color: context.appTextPrimary, fontSize: 14),
              decoration: InputDecoration(
                isDense: true,
                hintText: l10n.searchAccountsHint,
                hintStyle: TextStyle(color: context.appTextFaint),
                prefixIcon: Icon(Icons.search, color: context.appTextMuted, size: 22),
                suffixIcon: q.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, color: context.appTextMuted, size: 20),
                        onPressed: () {
                          _searchCtl.clear();
                          setState(() {});
                        },
                      )
                    : null,
                filled: true,
                fillColor: context.appCard,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: context.appBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: context.appBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: kAppPrimary),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
            ),
          ),
          Expanded(
            child: p.accounts.isEmpty
                ? Center(
                    child: Text(l10n.noAccountsYet, style: TextStyle(color: context.appTextFaint)))
                : filtered.isEmpty
                    ? Center(
                        child: Text(
                          q.isEmpty ? l10n.noAccounts : l10n.noAccountsMatch(q),
                          style: TextStyle(color: context.appTextFaint),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (ctx, i) => AccountCard(account: filtered[i]),
                      ),
          ),
        ]),
      );
    });
  }
}

void showAddAccountSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.appCard,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => const AddAccountSheet(),
  );
}

// ─── Account Card ─────────────────────────────────────────────────────────────

class AccountCard extends StatelessWidget {
  final Account account;
  const AccountCard({super.key, required this.account});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final badgeText = account.type == 'wallet'
        ? l10n.badgeWallet
        : account.type == 'expenses'
            ? l10n.badgeMyExpenses
            : l10n.badgeOthers;
    final badgeColor = account.type == 'wallet'
        ? const Color(0xFF60A5FA)
        : account.type == 'expenses'
            ? const Color(0xFF7C6CF0)
            : const Color(0xFFFB923C);

    return GestureDetector(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => AccountDetailScreen(accountId: account.id))),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: context.appCard, borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
                child: Text(account.name,
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600, color: context.appTextPrimary))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
              child: Text(badgeText,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: badgeColor)),
            ),
          ]),
          const SizedBox(height: 8),
          Text(
            fmtNum(context, account.type == 'others' ? account.holdingForThem : account.balance),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: account.type == 'others'
                  ? context.appTextPrimary
                  : account.balance < 0
                      ? const Color(0xFFF87171)
                      : context.appTextPrimary,
            ),
          ),
          if (account.type == 'others') ...[
            const SizedBox(height: 4),
            Text(l10n.othersHolding,
                style: TextStyle(fontSize: 10, color: context.appTextMuted, letterSpacing: 0.3)),
            const SizedBox(height: 8),
            _othersMiniLine(context, l10n.othersIOwe, account.iOweThem),
            _othersMiniLine(context, l10n.othersTheyOwe, account.theyOweMe),
          ],
          const SizedBox(height: 10),
          Consumer<AppProvider>(builder: (ctx, p, _) {
            final l10nCard = AppLocalizations.of(ctx)!;
            final count = p.transactionsForAccount(account.id).length;
            final ix = p.accounts.indexWhere((a) => a.id == account.id);
            final live = ix >= 0 ? p.accounts[ix] : account;
            return Row(
              children: [
                Expanded(
                  child: Text(l10nCard.transactionCount(count),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: context.appTextMuted)),
                ),
                IconButton(
                  tooltip: l10nCard.resetBalanceTooltip,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  icon: Icon(Icons.restart_alt_rounded, size: 22, color: Theme.of(ctx).colorScheme.primary),
                  onPressed: () => showResetBalanceDialog(ctx, live, p),
                ),
                if (account.type == 'others')
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(ctx).colorScheme.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => showModalBottomSheet(
                      context: ctx,
                      isScrollControlled: true,
                      backgroundColor: context.appCard,
                      shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
                      builder: (_) => DebtManageSheet(accountId: live.id, snapshot: live),
                    ),
                    child: Text(l10nCard.debtButton,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                  ),
                Tooltip(
                  message: l10nCard.newTransactionTooltip,
                  child: GestureDetector(
                    onTap: () => showModalBottomSheet(
                      context: ctx,
                      isScrollControlled: true,
                      backgroundColor: context.appCard,
                      shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
                      builder: (_) => AddTxnSheet(account: live),
                    ),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: kAppPrimary,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: kAppPrimary.withValues(alpha: 0.4), blurRadius: 10)],
                      ),
                      child: const Icon(Icons.compare_arrows_rounded, color: Colors.white, size: 22),
                    ),
                  ),
                ),
              ],
            );
          }),
        ]),
      ),
    );
  }
}

// ─── Account Detail Screen ────────────────────────────────────────────────────

class AccountDetailScreen extends StatelessWidget {
  final String accountId;
  const AccountDetailScreen({super.key, required this.accountId});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (ctx, p, _) {
      final l10n = AppLocalizations.of(ctx)!;
      final acc = p.accounts.firstWhere((a) => a.id == accountId,
          orElse: () =>
              Account(id: '', name: 'Deleted', type: 'expenses', balance: 0, lastUpdated: DateTime.fromMillisecondsSinceEpoch(0)));
      final txns = p.transactionsForAccount(accountId);
      return Scaffold(
        appBar: AppBar(
          title: Text(acc.name),
          actions: [
            IconButton(
              tooltip: l10n.resetBalanceTooltip,
              style: IconButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
              ),
              icon: const Icon(Icons.restart_alt_rounded),
              onPressed: () => showResetBalanceDialog(context, acc, p),
            ),
            IconButton(
              tooltip: l10n.newTransactionTooltip,
              icon: Icon(Icons.compare_arrows_rounded, color: Theme.of(context).colorScheme.primary),
              onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: context.appCard,
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
                builder: (_) => AddTxnSheet(account: acc),
              ),
            ),
            if (acc.type == 'others')
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                onPressed: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: context.appCard,
                  shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
                  builder: (_) => DebtManageSheet(accountId: acc.id, snapshot: acc),
                ),
                child: Text(l10n.debtButton, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              ),
            PopupMenuButton<String>(
              itemBuilder: (_) => [
                PopupMenuItem(value: 'rename', child: Text(l10n.renameAccountMenu)),
                const PopupMenuDivider(),
                PopupMenuItem(
                    value: 'delete',
                    child: Text(l10n.deleteAccountMenu, style: const TextStyle(color: Colors.redAccent)))
              ],
              onSelected: (v) {
                if (v == 'rename') {
                  showRenameAccountDialog(context, acc, p);
                  return;
                }
                if (v == 'delete') {
                  showDialog(
                    context: context,
                    builder: (dCtx) {
                      final dL10n = AppLocalizations.of(dCtx)!;
                      return AlertDialog(
                      backgroundColor: Theme.of(dCtx).colorScheme.surface,
                      title: Text(dL10n.deleteAccountTitle, style: TextStyle(color: Theme.of(dCtx).colorScheme.onSurface)),
                      content: Text(dL10n.deleteAccountBody,
                          style: TextStyle(color: Theme.of(dCtx).colorScheme.onSurface.withValues(alpha: 0.85))),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: Text(dL10n.cancel)),
                        TextButton(
                          onPressed: () {
                            p.deleteAccount(accountId);
                            Navigator.pop(context);
                            Navigator.pop(context);
                          },
                          child: Text(dL10n.delete, style: const TextStyle(color: Colors.redAccent)),
                        ),
                      ],
                    );
                    },
                  );
                }
              },
            ),
          ],
        ),
        body: Column(children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration:
                BoxDecoration(color: context.appCard, borderRadius: BorderRadius.circular(16)),
            child: acc.type == 'others'
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.accountTypeOthersMoney,
                          style: TextStyle(fontSize: 12, color: context.appTextMuted)),
                      const SizedBox(height: 10),
                      _othersDetailRow(context, l10n.othersHolding, acc.holdingForThem, kAppPrimary),
                      const SizedBox(height: 8),
                      _othersDetailRow(context, l10n.othersIOwe, acc.iOweThem, const Color(0xFFF87171)),
                      const SizedBox(height: 8),
                      _othersDetailRow(context, l10n.othersTheyOwe, acc.theyOweMe, const Color(0xFF4ADE80)),
                      const SizedBox(height: 8),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(l10n.txnCountShort(txns.length),
                            style: TextStyle(color: context.appTextMuted, fontSize: 12)),
                      ),
                    ],
                  )
                : Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(
                        acc.type == 'wallet' ? l10n.accountTypeWallet : l10n.accountTypeMyExpenses,
                        style: TextStyle(fontSize: 12, color: context.appTextMuted),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        fmtNum(context, acc.balance),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: acc.balance < 0 ? const Color(0xFFF87171) : kAppPrimary,
                        ),
                      ),
                    ]),
                    Text(l10n.txnCountShort(txns.length),
                        style: TextStyle(color: context.appTextMuted, fontSize: 12)),
                  ]),
          ),
          Expanded(
            child: CombinedRecordsPanel(accountId: accountId, expandList: true),
          ),
        ]),
      );
    });
  }
}

// ─── Debt / holding (others accounts) ─────────────────────────────────────────

enum _DebtApplyMode { add, subtract, setDebt }

class DebtManageSheet extends StatefulWidget {
  final String accountId;
  final Account snapshot;
  const DebtManageSheet({super.key, required this.accountId, required this.snapshot});

  @override
  State<DebtManageSheet> createState() => _DebtManageSheetState();
}

class _DebtManageSheetState extends State<DebtManageSheet> {
  late final TextEditingController _iOwe;
  late final TextEditingController _theyOwe;
  late final TextEditingController _note;
  _DebtApplyMode _mode = _DebtApplyMode.add;

  @override
  void initState() {
    super.initState();
    _iOwe = TextEditingController(text: '0');
    _theyOwe = TextEditingController(text: '0');
    _note = TextEditingController();
  }

  @override
  void dispose() {
    _iOwe.dispose();
    _theyOwe.dispose();
    _note.dispose();
    super.dispose();
  }

  void _setMode(_DebtApplyMode m) {
    final prev = _mode;
    final p = context.read<AppProvider>();
    final acc = p.accounts.firstWhere((x) => x.id == widget.accountId, orElse: () => widget.snapshot);
    setState(() {
      if (m == _DebtApplyMode.setDebt) {
        _iOwe.text = acc.iOweThem.toString();
        _theyOwe.text = acc.theyOweMe.toString();
      } else if (prev == _DebtApplyMode.setDebt &&
          (m == _DebtApplyMode.add || m == _DebtApplyMode.subtract)) {
        _iOwe.text = '0';
        _theyOwe.text = '0';
      }
      _mode = m;
    });
  }

  InputDecoration _dec(BuildContext context, String label) => InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: context.appTextMuted),
        filled: true,
        fillColor: context.appInputFill,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: context.appBorder)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: context.appBorder)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: kAppPrimary)),
      );

  Widget _modeBtn(BuildContext context, _DebtApplyMode m, IconData icon, [String? tip]) {
    final sel = _mode == m;
    return IconButton(
      tooltip: tip,
      padding: const EdgeInsets.all(10),
      style: IconButton.styleFrom(
        backgroundColor: sel ? kAppPrimary.withValues(alpha: 0.18) : Colors.transparent,
        foregroundColor: sel ? kAppPrimary : context.appTextMuted,
        side: BorderSide(color: sel ? kAppPrimary : context.appBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      icon: Icon(icon, size: 22),
      onPressed: () => _setMode(m),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.debtSheetTitle,
                style: TextStyle(
                    fontSize: 17, fontWeight: FontWeight.bold, color: context.appTextPrimary)),
            const SizedBox(height: 10),
            Consumer<AppProvider>(builder: (ctx, p, _) {
              final cur =
                  p.accounts.firstWhere((x) => x.id == widget.accountId, orElse: () => widget.snapshot);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _othersMiniLine(ctx, l10n.othersIOwe, cur.iOweThem),
                  _othersMiniLine(ctx, l10n.othersTheyOwe, cur.theyOweMe),
                  _othersMiniLine(ctx, l10n.othersHolding, cur.holdingForThem),
                ],
              );
            }),
            const SizedBox(height: 12),
            Row(
              children: [
                _modeBtn(context, _DebtApplyMode.add, Icons.add, l10n.debtModeAddTooltip),
                const SizedBox(width: 8),
                _modeBtn(context, _DebtApplyMode.subtract, Icons.remove, l10n.debtModeSubtractTooltip),
                const SizedBox(width: 8),
                _modeBtn(context, _DebtApplyMode.setDebt, Icons.restart_alt_rounded),
              ],
            ),
            if (_mode != _DebtApplyMode.setDebt) ...[
              const SizedBox(height: 6),
              Text(
                _mode == _DebtApplyMode.add ? l10n.debtModeAddTooltip : l10n.debtModeSubtractTooltip,
                style: TextStyle(fontSize: 11, height: 1.35, color: context.appTextMuted),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _iOwe,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              style: TextStyle(color: context.appTextPrimary),
              decoration: _dec(context, l10n.othersIOwe),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _theyOwe,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              style: TextStyle(color: context.appTextPrimary),
              decoration: _dec(context, l10n.othersTheyOwe),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _note,
              style: TextStyle(color: context.appTextPrimary),
              decoration: _dec(context, l10n.noteOptionalHint),
            ),
            const SizedBox(height: 18),
            Row(children: [
              Expanded(
                  child: OutlinedButton(
                      onPressed: () => Navigator.pop(context), child: Text(l10n.cancel))),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: kAppPrimary),
                  onPressed: () async {
                    final p = context.read<AppProvider>();
                    final di = double.tryParse(_iOwe.text.trim().replaceAll(',', '')) ?? 0;
                    final dto = double.tryParse(_theyOwe.text.trim().replaceAll(',', '')) ?? 0;
                    final acc =
                        p.accounts.firstWhere((x) => x.id == widget.accountId, orElse: () => widget.snapshot);
                    final prevI = acc.iOweThem;
                    final prevT = acc.theyOweMe;
                    final modeStr = _mode == _DebtApplyMode.add
                        ? 'add'
                        : _mode == _DebtApplyMode.subtract
                            ? 'subtract'
                            : 'set';
                    switch (_mode) {
                      case _DebtApplyMode.add:
                        await p.updateOthersBreakdown(
                          widget.accountId,
                          iOweThem: acc.iOweThem + di,
                          theyOweMe: acc.theyOweMe + dto,
                          holdingForThem: acc.holdingForThem,
                        );
                        break;
                      case _DebtApplyMode.subtract:
                        await p.updateOthersBreakdown(
                          widget.accountId,
                          iOweThem: math.max(0, acc.iOweThem - di),
                          theyOweMe: math.max(0, acc.theyOweMe - dto),
                          holdingForThem: acc.holdingForThem,
                        );
                        break;
                      case _DebtApplyMode.setDebt:
                        await p.updateOthersBreakdown(
                          widget.accountId,
                          iOweThem: di,
                          theyOweMe: dto,
                          holdingForThem: acc.holdingForThem,
                        );
                        break;
                    }
                    final a2 =
                        p.accounts.firstWhere((x) => x.id == widget.accountId, orElse: () => widget.snapshot);
                    await p.addDebtRecord(DebtRecord(
                      id: '${DateTime.now().millisecondsSinceEpoch}-dr',
                      accountId: widget.accountId,
                      date: DateTime.now(),
                      note: _note.text.trim(),
                      mode: modeStr,
                      prevIOwe: prevI,
                      prevTheyOwe: prevT,
                      newIOwe: a2.iOweThem,
                      newTheyOwe: a2.theyOweMe,
                    ));
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: Text(l10n.save, style: const TextStyle(color: Colors.white)),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

// ─── Summary Row ──────────────────────────────────────────────────────────────

class SummaryRow extends StatelessWidget {
  final String label;
  final double value;
  final bool highlight;
  const SummaryRow({super.key, required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    final positive = value >= 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: context.appCard, borderRadius: BorderRadius.circular(14)),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label,
            style: TextStyle(
                fontSize: 13,
                color: highlight ? context.appTextPrimary : context.appTextSecondary,
                fontWeight: highlight ? FontWeight.w700 : FontWeight.w500)),
        Text(
          '${positive ? '' : '-'} ${fmtNum(context, value.abs())}',
          style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: positive ? const Color(0xFF4ADE80) : const Color(0xFFF87171)),
        ),
      ]),
    );
  }
}

// ─── Mini Card ────────────────────────────────────────────────────────────────

class MiniCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  const MiniCard({super.key, required this.label, required this.amount, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: context.appCard, borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label.toUpperCase(),
              style: TextStyle(fontSize: 10, color: context.appTextMuted, letterSpacing: 0.8)),
          const SizedBox(height: 6),
          Text(fmtNum(context, amount),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ]),
      ),
    );
  }
}

// ─── Transaction Tile ─────────────────────────────────────────────────────────

void showTransactionDetail(
  BuildContext context,
  Transaction txn,
  String accountName, {
  String? linkedAccountName,
}) {
  final l10n = AppLocalizations.of(context)!;
  final isIn = txn.type == 'in';
  final isTransfer = txn.type == 'transfer';
  final typeLabel =
      isTransfer ? l10n.detailTransfer : isIn ? l10n.detailMoneyIn : l10n.detailMoneyOut;
  final color = isIn
      ? const Color(0xFF4ADE80)
      : isTransfer
          ? const Color(0xFF60A5FA)
          : const Color(0xFFF87171);
  final sign = isIn ? '+' : isTransfer ? '' : '-';
  final dateStr = fmtTxnDateLong(context, txn.date);
  final linkedLabel = txn.type == 'transfer'
      ? l10n.fieldTo
      : txn.type == 'in' && txn.linkedAccountId != null
          ? l10n.fieldFrom
          : l10n.fieldLinkedAccount;

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.appCard,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + MediaQuery.of(ctx).viewPadding.bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: ctx.appTextFaint,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(typeLabel, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
            const SizedBox(height: 8),
            Text(
              '${sign.isEmpty ? '' : sign}${fmtNum(ctx, txn.amount)}',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(height: 16),
            _detailRow(ctx, l10n.fieldAccount, accountName),
            const SizedBox(height: 8),
            _detailRow(ctx, l10n.fieldDate, dateStr),
            if (linkedAccountName != null) ...[
              const SizedBox(height: 8),
              _detailRow(ctx, linkedLabel, linkedAccountName),
            ],
            const SizedBox(height: 20),
            Text(l10n.noteLabel,
                style: TextStyle(fontSize: 11, color: ctx.appTextMuted, letterSpacing: 0.5)),
            const SizedBox(height: 6),
            Text(
              txn.note.isEmpty ? l10n.noNoteAdded : displayTxnNote(ctx, txn.note),
              style: TextStyle(
                fontSize: 15,
                height: 1.35,
                color: txn.note.isEmpty ? ctx.appTextFaint : ctx.appTextPrimary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _detailRow(BuildContext context, String label, String value) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 100,
        child: Text(label, style: TextStyle(fontSize: 12, color: context.appTextMuted)),
      ),
      Expanded(
          child: Text(value, style: TextStyle(fontSize: 13, color: context.appTextSecondary))),
    ],
  );
}

class TxnTile extends StatelessWidget {
  final Transaction txn;
  final String subtitle;
  final String? linkedAccountName;
  final VoidCallback? onDelete;
  const TxnTile({
    super.key,
    required this.txn,
    required this.subtitle,
    this.linkedAccountName,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIn = txn.type == 'in';
    final isTransfer = txn.type == 'transfer';
    final color = isIn
        ? const Color(0xFF4ADE80)
        : isTransfer
            ? const Color(0xFF60A5FA)
            : const Color(0xFFF87171);
    final sign = isIn ? '+' : isTransfer ? 'T ' : '-';
    final dateStr = fmtTxnDateShort(context, txn.date);

    return Material(
      color: context.appCard,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => showTransactionDetail(context, txn, subtitle, linkedAccountName: linkedAccountName),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    displayTxnNote(context, txn.note),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: context.appTextPrimary),
                  ),
                  const SizedBox(height: 3),
                  Text(subtitle, style: TextStyle(fontSize: 11, color: context.appTextMuted)),
                  const SizedBox(height: 2),
                  Text(dateStr, style: TextStyle(fontSize: 10, color: context.appTextMuted)),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 2),
                child: Text('$sign${fmtNum(context, txn.amount)}',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color)),
              ),
              if (onDelete != null)
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  icon: Icon(Icons.delete_outline, size: 18, color: context.appTextFaint),
                  onPressed: onDelete,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Add Account Sheet ────────────────────────────────────────────────────────

class AddAccountSheet extends StatefulWidget {
  const AddAccountSheet({super.key});
  @override
  State<AddAccountSheet> createState() => AddAccountSheetState();
}

class AddAccountSheetState extends State<AddAccountSheet> {
  final name = TextEditingController();
  final bal = TextEditingController();
  String type = 'wallet';
  String? _nameError;
  String? _balanceError;

  @override
  void dispose() {
    name.dispose();
    bal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final errColor = Theme.of(context).colorScheme.error;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.newAccountTitle,
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.bold, color: context.appTextPrimary)),
          const SizedBox(height: 16),
          TextField(
            controller: name,
            keyboardType: TextInputType.text,
            onChanged: (_) => setState(() => _nameError = null),
            style: TextStyle(color: context.appTextPrimary),
            decoration: InputDecoration(
              hintText: l10n.accountNameHint,
              hintStyle: TextStyle(color: context.appTextFaint),
              filled: true,
              fillColor: context.appInputFill,
              errorText: _nameError,
              errorStyle: TextStyle(fontSize: 11, color: errColor),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: context.appBorder)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: context.appBorder)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: kAppPrimary)),
            ),
          ),
          const SizedBox(height: 10),
          Row(children: [
            typeBtn(l10n.typeWallet, 'wallet'),
            const SizedBox(width: 10),
            typeBtn(l10n.typeMyExpenses, 'expenses'),
            const SizedBox(width: 10),
            typeBtn(l10n.typeOthersMoney, 'others'),
          ]),
          const SizedBox(height: 10),
          TextField(
            controller: bal,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() => _balanceError = null),
            style: TextStyle(color: context.appTextPrimary),
            decoration: InputDecoration(
              hintText: l10n.openingBalanceHint,
              hintStyle: TextStyle(color: context.appTextFaint),
              filled: true,
              fillColor: context.appInputFill,
              errorText: _balanceError,
              errorStyle: TextStyle(fontSize: 11, color: errColor),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: context.appBorder)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: context.appBorder)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: kAppPrimary)),
            ),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
                child: OutlinedButton(
                    onPressed: () => Navigator.pop(context), child: Text(l10n.cancel))),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: kAppPrimary),
                onPressed: () {
                  final trimmed = name.text.trim();
                  final balTrim = bal.text.trim();
                  String? nameErr;
                  String? balErr;
                  if (trimmed.isEmpty) {
                    nameErr = l10n.validationAccountNameRequired;
                  }
                  if (balTrim.isNotEmpty) {
                    final parsed = double.tryParse(balTrim.replaceAll(',', ''));
                    if (parsed == null) {
                      balErr = l10n.validationOpeningBalanceInvalid;
                    }
                  }
                  if (nameErr != null || balErr != null) {
                    setState(() {
                      _nameError = nameErr;
                      _balanceError = balErr;
                    });
                    return;
                  }
                  context.read<AppProvider>().addAccount(
                      trimmed, type, double.tryParse(balTrim.replaceAll(',', '')) ?? 0);
                  Navigator.pop(context);
                },
                child: Text(l10n.create, style: const TextStyle(color: Colors.white)),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget typeBtn(String label, String val) => Expanded(
    child: GestureDetector(
      onTap: () => setState(() => type = val),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(
              color: type == val ? kAppPrimary : context.appBorder, width: 1.5),
          borderRadius: BorderRadius.circular(10),
          color: type == val ? kAppPrimary.withValues(alpha: 0.1) : Colors.transparent,
        ),
        child: Center(
          child: Text(label,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: type == val ? kAppPrimary : context.appTextMuted)),
        ),
      ),
    ),
  );
}

// ─── Add Transaction Sheet ────────────────────────────────────────────────────

class AddTxnSheet extends StatefulWidget {
  final Account account;
  const AddTxnSheet({super.key, required this.account});
  @override
  State<AddTxnSheet> createState() => AddTxnSheetState();
}

class AddTxnSheetState extends State<AddTxnSheet> {
  final amount = TextEditingController();
  final note = TextEditingController();
  String type = 'in';
  String? transferTo;
  String? _amountError;
  String? _transferError;

  @override
  void dispose() {
    amount.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.watch<AppProvider>();
    final others = p.accounts.where((a) => a.id != widget.account.id).toList();
    final effectiveTransferTo = transferTo ?? (others.isNotEmpty ? others.first.id : null);
    final errColor = Theme.of(context).colorScheme.error;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.newTransactionTitle(widget.account.name),
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.bold, color: context.appTextPrimary)),
          const SizedBox(height: 14),
          Row(children: [
            txnTypeBtn(l10n.txnIn, 'in', const Color(0xFF4ADE80)),
            const SizedBox(width: 8),
            txnTypeBtn(l10n.txnOut, 'out', const Color(0xFFF87171)),
            const SizedBox(width: 8),
            txnTypeBtn(l10n.txnTransfer, 'transfer', const Color(0xFF60A5FA)),
          ]),
          if (_transferError != null) ...[
            const SizedBox(height: 6),
            Text(_transferError!, style: TextStyle(fontSize: 11, color: errColor)),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: amount,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() => _amountError = null),
            style: TextStyle(color: context.appTextPrimary),
            decoration: dec(l10n.amountHint, errorText: _amountError, errorColor: errColor),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: note,
            style: TextStyle(color: context.appTextPrimary),
            decoration: dec(l10n.noteOptionalHint),
          ),
          if (type == 'transfer' && others.isNotEmpty) ...[
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: effectiveTransferTo,
              dropdownColor: context.appCard,
              style: TextStyle(color: context.appTextPrimary),
              decoration: dec(l10n.transferToHint),
              items: others
                  .map((a) => DropdownMenuItem(value: a.id, child: Text(a.name)))
                  .toList(),
              onChanged: (v) => setState(() {
                transferTo = v;
                _transferError = null;
              }),
            ),
          ],
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
                child: OutlinedButton(
                    onPressed: () => Navigator.pop(context), child: Text(l10n.cancel))),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: kAppPrimary),
                onPressed: () {
                  final raw = amount.text.trim();
                  String? amtErr;
                  if (raw.isEmpty) {
                    amtErr = l10n.validationAmountRequired;
                  } else {
                    final parsed = double.tryParse(raw.replaceAll(',', ''));
                    if (parsed == null) {
                      amtErr = l10n.validationNumberInvalid;
                    } else if (parsed <= 0) {
                      amtErr = l10n.validationAmountPositive;
                    }
                  }
                  if (type == 'transfer' && others.isEmpty) {
                    setState(() {
                      _amountError = amtErr;
                      _transferError = l10n.validationTransferNeedsAccount;
                    });
                    return;
                  }
                  if (amtErr != null) {
                    setState(() {
                      _amountError = amtErr;
                      _transferError = null;
                    });
                    return;
                  }
                  final amt = double.tryParse(raw.replaceAll(',', ''))!;
                  if (type == 'transfer' && (effectiveTransferTo == null || others.isEmpty)) {
                    setState(() => _transferError = l10n.validationTransferNeedsAccount);
                    return;
                  }
                  context.read<AppProvider>().addTransaction(
                      widget.account.id, type, amt, note.text,
                      transferToId: type == 'transfer' ? effectiveTransferTo : null);
                  Navigator.pop(context);
                },
                child: Text(l10n.add, style: const TextStyle(color: Colors.white)),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget txnTypeBtn(String label, String val, Color activeColor) => Expanded(
    child: GestureDetector(
      onTap: () => setState(() {
        type = val;
        _amountError = null;
        _transferError = null;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          border: Border.all(
              color: type == val ? activeColor : context.appBorder, width: 1.5),
          borderRadius: BorderRadius.circular(10),
          color: type == val ? activeColor.withValues(alpha: 0.1) : Colors.transparent,
        ),
        child: Center(
          child: Text(label,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: type == val ? activeColor : context.appTextMuted)),
        ),
      ),
    ),
  );

  InputDecoration dec(String hint, {String? errorText, Color? errorColor}) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: context.appTextFaint),
    filled: true,
    fillColor: context.appInputFill,
    errorText: errorText,
    errorStyle: errorText != null
        ? TextStyle(fontSize: 11, color: errorColor ?? Theme.of(context).colorScheme.error)
        : null,
    border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: context.appBorder)),
    enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: context.appBorder)),
    focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: kAppPrimary)),
  );
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

String displayTxnNote(BuildContext context, String note) {
  final l10n = AppLocalizations.of(context)!;
  if (note == 'Opening Balance') return l10n.openingBalance;
  if (note == 'Money In') return l10n.moneyIn;
  if (note == 'Money Out') return l10n.moneyOut;
  if (note == 'Balance reset') return l10n.balanceAdjustment;
  final toMatch = RegExp(r'^Transfer to (.+)$').firstMatch(note);
  if (toMatch != null) return l10n.transferToName(toMatch.group(1)!);
  final fromMatch = RegExp(r'^Transfer from (.+)$').firstMatch(note);
  if (fromMatch != null) return l10n.transferFromName(fromMatch.group(1)!);
  return note;
}

String fmtTxnDateShort(BuildContext context, DateTime d) {
  final lc = Localizations.localeOf(context).toString();
  return DateFormat('MMM d, yyyy  HH:mm', lc).format(d);
}

String fmtTxnDateLong(BuildContext context, DateTime d) {
  final lc = Localizations.localeOf(context).toString();
  return DateFormat('EEEE, MMM d, yyyy · HH:mm', lc).format(d);
}

String fmtNum(BuildContext context, double n) {
  final lc = Localizations.localeOf(context).toLanguageTag();
  return NumberFormat('#,##0.00', lc).format(n);
}