import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';

class ProofCheckDialog extends StatefulWidget {
  final String title;
  final String scheduledOrTarget;
  final MomentItem? proofMoment;
  final ProofStatus proofStatus;
  final VoidCallback? onUploadProof;
  final void Function(String momentId, bool approved, [String? reason])? onVerify;

  const ProofCheckDialog({
    super.key,
    required this.title,
    required this.scheduledOrTarget,
    required this.proofMoment,
    required this.proofStatus,
    this.onUploadProof,
    this.onVerify,
  });

  @override
  State<ProofCheckDialog> createState() => _ProofCheckDialogState();
}

class _ProofCheckDialogState extends State<ProofCheckDialog> {
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final moment = widget.proofMoment;
    final hasProof = moment != null;
    final isVerified = widget.proofStatus == ProofStatus.verified;
    final isRejected = widget.proofStatus == ProofStatus.rejected;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Activity Completion Check',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: const Color(0xFFF5F5F5),
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 32,
                        height: 32,
                        child: Icon(Icons.close,
                            color: AppTheme.textSecondary, size: 17),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _StepRow(
                step: 1,
                done: true,
                title: 'Scheduled / Accepted',
                subtitle: widget.scheduledOrTarget,
              ),
              _StepRow(
                step: 2,
                done: hasProof && !isRejected,
                title: 'Photo & Note Proof Uploaded to Moments',
                subtitle: hasProof
                    ? '${moment.proofSubmittedBy == PartnerRole.female ? 'Priya' : 'Arjun'} · ${moment.proofTimestamp ?? 'Just now'}'
                    : 'Waiting for proof upload with photo, check-in, or note',
              ),
              _StepRow(
                step: 3,
                done: isVerified,
                title: 'Partner Verification Check',
                subtitle: isVerified
                    ? 'Verified & approved by partner'
                    : isRejected
                        ? 'Declined: ${moment?.proofRejectionReason ?? 'Needs clearer proof'}'
                        : hasProof
                            ? 'Ready for partner review'
                            : 'Completes once partner verifies proof',
              ),
              if (hasProof) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.background,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (moment.imageBytes != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.memory(
                            moment.imageBytes!,
                            height: 140,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        )
                      else if (moment.imageUrl != null &&
                          moment.imageUrl!.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            moment.imageUrl!,
                            height: 140,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      if (moment.imageBytes != null ||
                          (moment.imageUrl != null &&
                              moment.imageUrl!.isNotEmpty))
                        const SizedBox(height: 8),
                      Text(
                        moment.text,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      if (moment.proofLocation != null &&
                          moment.proofLocation!.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.location_on,
                                size: 14, color: AppTheme.secondary),
                            const SizedBox(width: 4),
                            Text(
                              moment.proofLocation!,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.secondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              if (hasProof && !isVerified && widget.onVerify != null) ...[
                TextField(
                  controller: _reasonController,
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Optional note if declining proof...',
                    hintStyle: const TextStyle(
                        fontSize: 12.5, color: AppTheme.textMuted),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Material(
                        color: AppTheme.success,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: () {
                            widget.onVerify!(moment.id, true);
                            Navigator.of(context).pop();
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 11),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.check_circle_outline,
                                    size: 16, color: Colors.white),
                                SizedBox(width: 6),
                                Text(
                                  'Verify & Accept',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Material(
                        color: AppTheme.danger.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: () {
                            widget.onVerify!(
                                moment.id, false, _reasonController.text);
                            Navigator.of(context).pop();
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 11),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.cancel_outlined,
                                    size: 16, color: AppTheme.danger),
                                SizedBox(width: 6),
                                Text(
                                  'Decline Proof',
                                  style: TextStyle(
                                    color: AppTheme.danger,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ] else if (!hasProof && widget.onUploadProof != null) ...[
                Material(
                  color: AppTheme.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.onUploadProof!();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt_outlined,
                              size: 16, color: AppTheme.primary),
                          SizedBox(width: 6),
                          Text(
                            'Upload Photo Proof',
                            style: TextStyle(
                              color: AppTheme.primary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final int step;
  final bool done;
  final String title;
  final String subtitle;

  const _StepRow({
    required this.step,
    required this.done,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? AppTheme.success : const Color(0xFFE5E7EB),
            ),
            child: done
                ? const Icon(Icons.check, color: Colors.white, size: 14)
                : Text(
                    '$step',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                    ),
                  ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppTheme.textSecondary,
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
