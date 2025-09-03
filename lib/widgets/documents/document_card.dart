import 'package:flutter/material.dart';

import '../../models/document_model.dart';
import '../../core/theme/app_colors.dart';

class DocumentCard extends StatelessWidget {
  final LegalDocumentModel document;
  final VoidCallback? onTap;
  final bool showRelevanceScore;

  const DocumentCard({
    super.key,
    required this.document,
    this.onTap,
    this.showRelevanceScore = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row with type and status
              _buildHeaderRow(),

              const SizedBox(height: 8),

              // Title
              Text(
                document.fullTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurface,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 8),

              // Summary (if available)
              if (document.summary != null && document.summary!.isNotEmpty) ...[
                Text(
                  document.summary!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
              ],

              // Footer with dates and relevance
              _buildFooterRow(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderRow() {
    return Row(
      children: [
        // Document type with icon
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getTypeColor().withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                document.typeIcon,
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(width: 4),
              Text(
                document.type,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _getTypeColor(),
                ),
              ),
            ],
          ),
        ),

        const Spacer(),

        // Status badge
        _buildStatusBadge(),

        // Relevance score (if showing)
        if (showRelevanceScore && document.relevanceScore != null) ...[
          const SizedBox(width: 8),
          _buildRelevanceScore(),
        ],
      ],
    );
  }

  Widget _buildStatusBadge() {
    Color statusColor;
    String statusText;

    switch (document.status.toLowerCase()) {
      case 'active':
        statusColor = AppColors.activeStatus;
        statusText = 'Còn hiệu lực';
        break;
      case 'expired':
        statusColor = AppColors.expiredStatus;
        statusText = 'Hết hiệu lực';
        break;
      case 'draft':
        statusColor = AppColors.draftStatus;
        statusText = 'Bản thảo';
        break;
      default:
        statusColor = AppColors.onSurfaceVariant;
        statusText = document.statusText;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: statusColor,
        ),
      ),
    );
  }

  Widget _buildRelevanceScore() {
    final score = document.relevanceScore!;
    final percentage = (score * 100).round();

    Color scoreColor;
    if (score >= 0.8) {
      scoreColor = AppColors.success;
    } else if (score >= 0.6) {
      scoreColor = AppColors.warning;
    } else {
      scoreColor = AppColors.onSurfaceVariant;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: scoreColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.bar_chart,
            size: 10,
            color: scoreColor,
          ),
          const SizedBox(width: 2),
          Text(
            '$percentage%',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: scoreColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterRow(BuildContext context) {
    return Row(
      children: [
        // Publish date
        _buildDateInfo(
          icon: Icons.calendar_today,
          label: 'Ban hành',
          date: document.formattedPublishDate,
          context: context,
        ),

        const SizedBox(width: 16),

        // Effective date
        _buildDateInfo(
          icon: Icons.schedule,
          label: 'Hiệu lực',
          date: document.formattedEffectiveDate,
          context: context,
        ),

        const Spacer(),

        // Agency (if available)
        if (document.agency != null && document.agency!.isNotEmpty)
          Flexible(
            child: Text(
              document.agency!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }

  Widget _buildDateInfo({
    required IconData icon,
    required String label,
    required String date,
    required BuildContext context,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: AppColors.onSurfaceVariant,
        ),
        const SizedBox(width: 4),
        Text(
          '$label: $date',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
        ),
      ],
    );
  }

  Color _getTypeColor() {
    return AppColors.documentTypeColors[document.type] ?? AppColors.primary;
  }
}
