import 'package:flutter/material.dart';
import 'package:mango_classifier/models/mango_info.dart';
import '../constants/app_colors.dart';

class MangoInfoCard extends StatelessWidget {
  final MangoInfo info;
  final String confidence;
  final String modelName;

  const MangoInfoCard({
    super.key,
    required this.info,
    required this.confidence,
    required this.modelName,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final confidenceValue = double.tryParse(confidence) ?? 0;
    final confidenceColor = _getConfidenceColor(confidenceValue);
    final isUnknown = info.origin == 'Unknown';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Model chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.model_training,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Text(modelName, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: 15),

          // Header with mango icon
          Row(
            children: [
              Icon(
                isUnknown ? Icons.help_outline : Icons.food_bank_outlined,
                color:
                    isUnknown ? AppColors.warning : theme.colorScheme.primary,
                size: 30,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  info.name,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isUnknown ? AppColors.warning : null,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),

          // Confidence badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            decoration: BoxDecoration(
              color: confidenceColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(50),
              border: Border.all(
                color: confidenceColor.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified, size: 18, color: confidenceColor),
                const SizedBox(width: 8),
                Text(
                  '$confidence% Confidence',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: confidenceColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Details grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 15,
            children: [
              _buildDetailItem(
                context,
                icon: Icons.location_on_outlined,
                label: 'Origin',
                value: info.origin,
                isUnknown: isUnknown,
              ),
              _buildDetailItem(
                context,
                icon: Icons.emoji_food_beverage_outlined,
                label: 'Taste',
                value: info.taste,
                isUnknown: isUnknown,
              ),
              _buildDetailItem(
                context,
                icon: Icons.calendar_today_outlined,
                label: 'Season',
                value: info.season,
                isUnknown: isUnknown,
              ),
              if (info.imageUrl != null)
                _buildDetailItem(
                  context,
                  icon: Icons.link,
                  label: 'More Info',
                  value: 'Online source',
                ),
            ],
          ),
          const SizedBox(height: 20),

          // Description
          Text(
            info.description,
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.5,
              color: isUnknown ? AppColors.warning : null,
            ),
          ),
          if (isUnknown) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.warning, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'This mango variety is not in our database',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    bool isUnknown = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color:
              isUnknown
                  ? AppColors.warning
                  : Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: isUnknown ? AppColors.warning : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence > 75) return AppColors.highConfidence;
    if (confidence > 50) return AppColors.mediumConfidence;
    return AppColors.lowConfidence;
  }
}
