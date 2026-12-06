import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:vngrocery/core/utils/media_url.dart';
import 'package:vngrocery/data/models.dart';
import 'package:vngrocery/l10n/app_localizations.dart';
import 'package:vngrocery/theme/app_colors.dart';
import 'package:vngrocery/theme/app_palette.dart';
import 'package:vngrocery/utils/format.dart';

/// The labels a seller claims for a product, in the state an admin left them.
///
/// Rejected ones are dropped entirely: a buyer has no use for a claim the
/// platform refused, and showing it would let a seller advertise a label by
/// submitting it. Pending and expired ones stay, marked as such, because
/// hiding them would read as "no certification" when the truth is "not
/// checked yet" and "was true last year".
class ProductCertifications extends StatelessWidget {
  final List<Certification> certifications;

  const ProductCertifications({super.key, required this.certifications});

  /// The label to show, in order: verified and current first, then pending,
  /// then lapsed. Rejected are not shown at all.
  static List<Certification> visible(List<Certification> certifications) {
    final shown = certifications
        .where((item) => item.status != Certification.statusRejected)
        .toList();
    shown.sort((a, b) {
      int rank(Certification item) {
        if (item.trusted) return 0;
        if (item.status == Certification.statusPending) return 1;
        return 2;
      }

      final byRank = rank(a).compareTo(rank(b));
      return byRank != 0 ? byRank : a.kind.compareTo(b.kind);
    });
    return shown;
  }

  static String kindLabel(AppLocalizations l10n, Certification cert) =>
      switch (cert.kind) {
        'ocop' =>
          cert.ocopStars > 0
              ? l10n.productCertificationsOcopStars(cert.ocopStars)
              : l10n.productCertKindOcop,
        'vietgap' => l10n.productCertKindVietgap,
        'globalgap' => l10n.productCertKindGlobalgap,
        'organic' => l10n.productCertKindOrganic,
        'haccp' => l10n.productCertKindHaccp,
        _ => cert.name.isNotEmpty ? cert.name : l10n.productCertKindOther,
      };

  @override
  Widget build(BuildContext context) {
    final shown = visible(certifications);
    if (shown.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.productCertificationsTitle,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        for (final cert in shown) ...[
          _CertificationCard(cert: cert),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _CertificationCard extends StatelessWidget {
  final Certification cert;

  const _CertificationCard({required this.cert});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    // Green only for a label that is both approved and still in date. Anything
    // else is amber: the point of the colour is whether a buyer may rely on it.
    final trusted = cert.trusted;
    final tint = trusted ? AppColors.trustGreenBg : AppColors.warningBg;
    final ink = trusted ? AppColors.trustGreen : AppColors.warningText;

    final details = <String>[
      if (cert.issuer.isNotEmpty) l10n.productCertificationsIssuer(cert.issuer),
      if (cert.certificateNo.isNotEmpty)
        l10n.productCertificationsNumber(cert.certificateNo),
      if (cert.expiresAt != null)
        l10n.productCertificationsValidUntil(formatDateTime(cert.expiresAt!)),
    ];
    final note = switch (cert.status) {
      Certification.statusPending => l10n.productCertificationsPendingNote,
      _ when cert.expired => l10n.productCertificationsExpiredNote,
      _ => '',
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                trusted ? Icons.verified : Icons.pending_outlined,
                size: 18,
                color: ink,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  ProductCertifications.kindLabel(l10n, cert),
                  style: TextStyle(fontWeight: FontWeight.bold, color: ink),
                ),
              ),
            ],
          ),
          if (details.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              details.join(' · '),
              style: TextStyle(fontSize: 12, color: palette.textSecondary),
            ),
          ],
          if (note.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(note, style: TextStyle(fontSize: 12, color: ink)),
          ],
          if (resolveMediaUrl(cert.documentUrl) case final docUrl?) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: docUrl,
                height: 140,
                width: double.infinity,
                fit: BoxFit.cover,
                errorWidget: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
