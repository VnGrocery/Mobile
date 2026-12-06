import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:vngrocery/core/ui/app_feedback.dart';
import 'package:vngrocery/core/utils/media_url.dart';
import 'package:vngrocery/data/models.dart';
import 'package:vngrocery/data/repositories.dart';
import 'package:vngrocery/l10n/app_localizations.dart';
import 'package:vngrocery/screens/camera_capture_screen.dart';
import 'package:vngrocery/theme/app_palette.dart';
import 'package:vngrocery/utils/format.dart';

/// Lets a seller claim labels for a product: OCOP, VietGAP, organic and so on.
///
/// The form never offers a status field. A claim leaves here as
/// pending_review and only an admin can move it, so the worst a seller can do
/// is wait. Editing a claim an admin already passed sends it back to the queue
/// - that rule lives on the server, and the hint here says so out loud rather
/// than letting a seller discover it after the badge disappears.
class SellerCertificationsEditor extends StatefulWidget {
  static const kinds = [
    'ocop',
    'vietgap',
    'globalgap',
    'organic',
    'haccp',
    'other',
  ];

  final List<Certification> initial;
  final ValueChanged<List<Certification>> onChanged;

  const SellerCertificationsEditor({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  static String kindLabel(AppLocalizations l10n, String kind) => switch (kind) {
    'ocop' => l10n.productCertKindOcop,
    'vietgap' => l10n.productCertKindVietgap,
    'globalgap' => l10n.productCertKindGlobalgap,
    'organic' => l10n.productCertKindOrganic,
    'haccp' => l10n.productCertKindHaccp,
    _ => l10n.productCertKindOther,
  };

  @override
  State<SellerCertificationsEditor> createState() =>
      _SellerCertificationsEditorState();
}

class _SellerCertificationsEditorState
    extends State<SellerCertificationsEditor> {
  final _rows = <_CertRow>[];

  @override
  void initState() {
    super.initState();
    for (final cert in widget.initial) {
      _rows.add(_CertRow.from(cert));
    }
  }

  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  void _publish() {
    widget.onChanged([for (final row in _rows) row.toCertification()]);
  }

  void _add() {
    setState(() => _rows.add(_CertRow()));
  }

  void _remove(int index) {
    setState(() => _rows.removeAt(index).dispose());
    _publish();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.sellerCertsTitle,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.sellerCertsHint,
          style: TextStyle(fontSize: 12, color: context.palette.textSecondary),
        ),
        const SizedBox(height: 12),
        for (final (index, row) in _rows.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _CertCard(
              row: row,
              onChanged: _publish,
              onRemove: () => _remove(index),
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const ValueKey('seller_certs.add'),
            onPressed: _add,
            icon: const Icon(Icons.add, size: 20),
            label: Text(l10n.sellerCertsAdd),
          ),
        ),
      ],
    );
  }
}

class _CertCard extends StatefulWidget {
  final _CertRow row;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  const _CertCard({
    required this.row,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  State<_CertCard> createState() => _CertCardState();
}

class _CertCardState extends State<_CertCard> {
  bool _uploadingDoc = false;

  Future<void> _pickDocumentPhoto() async {
    if (_uploadingDoc) return;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final photo = await Navigator.push<Uint8List>(
      context,
      MaterialPageRoute(
        builder: (_) => CameraCaptureScreen(
          hint: isEn
              ? 'Take a clear photo of your certificate document'
              : 'Chụp rõ ảnh giấy chứng nhận (VietGAP, OCOP...)',
        ),
      ),
    );
    if (photo == null || !mounted) return;
    final remote = AppRepositories.instance.products.remote;
    if (remote == null) return;
    setState(() => _uploadingDoc = true);
    try {
      final url = await remote.uploadImage(photo);
      if (!mounted) return;
      if (url != null && url.isNotEmpty) {
        setState(() => widget.row.documentUrl = url);
        widget.onChanged();
        AppFeedback.showSnackBar(
          context,
          isEn ? 'Certificate photo attached' : 'Đã đính kèm ảnh chứng nhận',
        );
      } else {
        AppFeedback.showSnackBar(
          context,
          isEn ? 'Photo upload failed' : 'Không tải được ảnh chứng nhận',
          icon: Icons.error_outline,
        );
      }
    } catch (_) {
      if (!mounted) return;
      AppFeedback.showSnackBar(
        context,
        isEn ? 'Photo upload failed' : 'Không tải được ảnh chứng nhận',
        icon: Icons.error_outline,
      );
    } finally {
      if (mounted) setState(() => _uploadingDoc = false);
    }
  }

  Future<void> _pickExpiry() async {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.row.expiresAt ?? now,
      // A certificate that lapsed years ago is still worth recording, and none
      // of them run longer than a decade.
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 10),
      helpText: l10n.sellerCertsExpiryLabel,
    );
    if (picked == null) return;
    setState(() => widget.row.expiresAt = picked);
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final row = widget.row;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: row.kind,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.sellerCertsKindLabel,
                    isDense: true,
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    for (final kind in SellerCertificationsEditor.kinds)
                      DropdownMenuItem(
                        value: kind,
                        child: Text(
                          SellerCertificationsEditor.kindLabel(l10n, kind),
                        ),
                      ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      row.kind = value;
                      // The server rejects an OCOP claim without a star count
                      // and refuses stars on anything else, so the default
                      // moves with the kind instead of failing on save.
                      row.stars = value == 'ocop'
                          ? (row.stars == 0 ? 3 : row.stars)
                          : 0;
                    });
                    widget.onChanged();
                  },
                ),
              ),
              IconButton(
                onPressed: widget.onRemove,
                tooltip: l10n.sellerCertsRemove,
                icon: const Icon(Icons.close, size: 20),
              ),
            ],
          ),
          if (row.kind == 'ocop') ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  l10n.sellerCertsStarsLabel,
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(width: 8),
                for (var star = 1; star <= 5; star++)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: '$star',
                    onPressed: () {
                      setState(() => row.stars = star);
                      widget.onChanged();
                    },
                    icon: Icon(
                      star <= row.stars ? Icons.star : Icons.star_border,
                      size: 20,
                      color: Colors.amber,
                    ),
                  ),
              ],
            ),
          ],
          if (row.kind == 'other') ...[
            const SizedBox(height: 8),
            TextField(
              controller: row.name,
              onChanged: (_) => widget.onChanged(),
              decoration: InputDecoration(
                labelText: l10n.sellerCertsNameLabel,
                isDense: true,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
          const SizedBox(height: 8),
          TextField(
            controller: row.issuer,
            onChanged: (_) => widget.onChanged(),
            decoration: InputDecoration(
              labelText: l10n.sellerCertsIssuerLabel,
              isDense: true,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: row.number,
            onChanged: (_) => widget.onChanged(),
            decoration: InputDecoration(
              labelText: l10n.sellerCertsNumberLabel,
              isDense: true,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                TextButton.icon(
                  onPressed: _pickExpiry,
                  icon: const Icon(Icons.event, size: 20),
                  label: Text(
                    row.expiresAt == null
                        ? l10n.sellerCertsExpiryLabel
                        : formatDateTime(row.expiresAt!),
                  ),
                ),
                TextButton.icon(
                  onPressed: _uploadingDoc ? null : _pickDocumentPhoto,
                  icon: _uploadingDoc
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.photo_camera_outlined, size: 20),
                  label: Text(
                    row.documentUrl.isNotEmpty
                        ? (Localizations.localeOf(context).languageCode == 'en'
                              ? 'Replace photo'
                              : 'Đổi ảnh chứng nhận')
                        : (Localizations.localeOf(context).languageCode == 'en'
                              ? 'Attach certificate photo'
                              : 'Chụp ảnh chứng nhận'),
                  ),
                ),
              ],
            ),
          ),
          if (resolveMediaUrl(row.documentUrl) case final previewUrl?) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: previewUrl,
                height: 110,
                width: double.infinity,
                fit: BoxFit.cover,
                errorWidget: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ],
          if (row.status.isNotEmpty &&
              row.status != Certification.statusPending)
            Text(
              l10n.sellerCertsReviewedNote,
              style: TextStyle(fontSize: 12, color: palette.textSecondary),
            ),
        ],
      ),
    );
  }
}

/// The editable state of one claim. Holds the id so an edit updates the label
/// the admin already looked at instead of adding a second copy of it.
class _CertRow {
  final String certId;
  final String status;
  String kind;
  int stars;
  DateTime? issuedAt;
  DateTime? expiresAt;
  String documentUrl;
  final TextEditingController name;
  final TextEditingController issuer;
  final TextEditingController number;

  _CertRow({
    this.certId = '',
    this.status = '',
    this.kind = 'ocop',
    this.stars = 3,
    this.issuedAt,
    this.expiresAt,
    this.documentUrl = '',
    String name = '',
    String issuer = '',
    String number = '',
  }) : name = TextEditingController(text: name),
       issuer = TextEditingController(text: issuer),
       number = TextEditingController(text: number);

  factory _CertRow.from(Certification cert) => _CertRow(
    certId: cert.certId,
    status: cert.status,
    kind: cert.kind.isEmpty ? 'ocop' : cert.kind,
    stars: cert.ocopStars,
    issuedAt: cert.issuedAt,
    expiresAt: cert.expiresAt,
    documentUrl: cert.documentUrl,
    name: cert.name,
    issuer: cert.issuer,
    number: cert.certificateNo,
  );

  Certification toCertification() => Certification(
    certId: certId,
    kind: kind,
    name: name.text.trim(),
    issuer: issuer.text.trim(),
    certificateNo: number.text.trim(),
    ocopStars: kind == 'ocop' ? stars : 0,
    issuedAt: issuedAt,
    expiresAt: expiresAt,
    documentUrl: documentUrl,
    status: status.isEmpty ? Certification.statusPending : status,
  );

  void dispose() {
    name.dispose();
    issuer.dispose();
    number.dispose();
  }
}
