import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../di/kyc_providers.dart';
import '../../../domain/entities/kyc_document.dart';
import '../../common/haptic_mixin.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/kyc/status_badge.dart';
import 'kyc_submission_screen.dart';

/// KYC status display screen — shows pending/approved/rejected states.
///
/// Listens to real-time KYC status via GraphQL subscription.
/// All UI text in French. Dark theme.
class KycStatusScreen extends ConsumerStatefulWidget {
  final String artisanId;

  const KycStatusScreen({
    super.key,
    required this.artisanId,
  });

  @override
  ConsumerState<KycStatusScreen> createState() => _KycStatusScreenState();
}

class _KycStatusScreenState extends ConsumerState<KycStatusScreen> {
  KycDocument? _kycDocument;
  bool _isLoading = true;
  String? _error;
  StreamSubscription<KycDocument>? _subscription;

  @override
  void initState() {
    super.initState();
    _startSubscription();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _startSubscription() async {
    try {
      final datasource = ref.read(kycGraphqlDatasourceProvider);
      _subscription = datasource.subscribeKycStatus(widget.artisanId).listen(
        (document) {
          if (mounted) {
            setState(() {
              _kycDocument = document;
              _isLoading = false;
              _error = null;
            });
          }
        },
        onError: (e) {
          if (mounted) {
            setState(() {
              _error = e is AppException ? e.message : 'Erreur de connexion';
              _isLoading = false;
            });
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Impossible de charger le statut';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: AppBar(
          title: const Text('Statut de vérification'),
          centerTitle: true,
          backgroundColor: AppColors.canvas,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null && _kycDocument == null) {
      return Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: AppBar(
          title: const Text('Statut de vérification'),
          centerTitle: true,
          backgroundColor: AppColors.canvas,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.screenPaddingH),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, color: AppColors.danger, size: 64),
                const SizedBox(height: AppSpacing.md),
                Text(
                  _error!,
                  style: AppTextStyles.bodyStrong.copyWith(
                    color: AppColors.inkMuted,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  text: 'Réessayer',
                  onPressed: () {
                    setState(() {
                      _isLoading = true;
                      _error = null;
                    });
                    _startSubscription();
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }

    final status = _kycDocument?.status ?? KycStatus.pending;
    final rejectionReason = _kycDocument?.rejectionReason;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Statut de vérification'),
        centerTitle: true,
        backgroundColor: AppColors.canvas,
        automaticallyImplyLeading: status != KycStatus.pending,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPaddingH,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            children: [
              const Spacer(flex: 2),

              // Status badge.
              StatusBadge(status: status, size: 96),

              const SizedBox(height: AppSpacing.xl),

              // Status title.
              Text(
                _statusTitle(status),
                style: AppTextStyles.headline.copyWith(
                  color: _statusTextColor(status),
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppSpacing.md),

              // Description text.
              Text(
                _statusDescription(status),
                style: AppTextStyles.body.copyWith(
                  color: AppColors.inkMuted,
                ),
                textAlign: TextAlign.center,
              ),

              // Rejection reason card (rejected state only).
              if (status == KycStatus.rejected && rejectionReason != null) ...[
                const SizedBox(height: AppSpacing.xl),
                _buildRejectionCard(rejectionReason),
              ],

              const Spacer(flex: 3),

              // Action buttons.
              _buildActionButtons(status),

              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRejectionCard(String reason) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.danger.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: AppColors.danger,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Motif du rejet',
            style: AppTextStyles.bodyStrong.copyWith(
              color: AppColors.danger,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            reason,
            style: AppTextStyles.body.copyWith(
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(KycStatus status) {
    switch (status) {
      case KycStatus.pending:
        return const SizedBox.shrink();

      case KycStatus.approved:
        return PrimaryButton(
          text: 'Commencer',
          onPressed: () {
            HapticFeedbackHelper.conditional(
              () => HapticFeedbackHelper.accept(),
              context,
            );
            Navigator.of(context).pushReplacementNamed('/home');
          },
        );

      case KycStatus.rejected:
        return PrimaryButton(
          text: 'Soumettre à nouveau',
          onPressed: () {
            HapticFeedbackHelper.conditional(
              () => HapticFeedbackHelper.accept(),
              context,
            );
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => KycSubmissionScreen(
                  artisanId: widget.artisanId,
                ),
              ),
            );
          },
        );
    }
  }

  String _statusTitle(KycStatus status) {
    switch (status) {
      case KycStatus.pending:
        return 'En cours de vérification';
      case KycStatus.approved:
        return 'Vérifié';
      case KycStatus.rejected:
        return 'Rejeté';
    }
  }

  String _statusDescription(KycStatus status) {
    switch (status) {
      case KycStatus.pending:
        return 'Votre dossier est en cours d\'examen par notre équipe. Délai: 24-48h.';
      case KycStatus.approved:
        return 'Félicitations ! Votre profil artisan est maintenant vérifié. Vous pouvez recevoir des demandes et apparaître dans les résultats de recherche.';
      case KycStatus.rejected:
        return 'Votre dossier a été rejeté. Veuillez corriger les problèmes et soumettre à nouveau.';
    }
  }

  Color _statusTextColor(KycStatus status) {
    switch (status) {
      case KycStatus.pending:
        return AppColors.warning;
      case KycStatus.approved:
        return AppColors.primary;
      case KycStatus.rejected:
        return AppColors.danger;
    }
  }
}
