import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// First-run 3-action onboarding card displayed on [BookshelfScreen] when the
/// user's library has zero books, disappearing automatically once ≥ 1 book exists.
class OnboardingCtaCard extends StatelessWidget {
  final VoidCallback onImportCsv;
  final VoidCallback onScanShelf;
  final VoidCallback onBrowseClassics;

  const OnboardingCtaCard({
    super.key,
    required this.onImportCsv,
    required this.onScanShelf,
    required this.onBrowseClassics,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('first_run_onboarding_card'),
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.primaryBurgundy.withOpacity(0.14),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryBurgundy.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.auto_stories_outlined,
                  color: AppColors.primaryBurgundy,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Start Your Library',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    Text(
                      'Pick a quick way to fill your first shelf',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _OnboardingActionTile(
            icon: Icons.file_upload_outlined,
            color: Colors.teal.shade700,
            title: 'Import Goodreads/StoryGraph',
            subtitle: 'Bring in your existing library & ratings in seconds',
            onTap: onImportCsv,
          ),
          const SizedBox(height: 8),
          _OnboardingActionTile(
            icon: Icons.document_scanner_outlined,
            color: Colors.purple.shade700,
            title: 'Scan Your First Shelf',
            subtitle: 'Batch scan ISBN barcodes right off physical covers',
            onTap: onScanShelf,
          ),
          const SizedBox(height: 8),
          _OnboardingActionTile(
            icon: Icons.public,
            color: AppColors.primaryBurgundy,
            title: 'Browse Free Classics',
            subtitle: 'Download public-domain EPUBs to read offline',
            onTap: onBrowseClassics,
          ),
        ],
      ),
    );
  }
}

class _OnboardingActionTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _OnboardingActionTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withOpacity(0.06),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 18, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
