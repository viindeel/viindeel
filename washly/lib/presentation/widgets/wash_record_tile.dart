import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../domain/entities/wash_record_entity.dart';

class WashRecordTile extends StatelessWidget {
  final WashRecordEntity record;
  final VoidCallback onDelete;

  const WashRecordTile({
    super.key,
    required this.record,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryGreen.withOpacity(0.1),
          child: const Icon(
            Icons.local_car_wash,
            color: AppTheme.primaryGreen,
            size: 20,
          ),
        ),
        title: Text(
          AppDateUtils.formatDateLong(record.date),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (record.notes != null && record.notes!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  record.notes!,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (record.weatherCondition != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  record.weatherCondition!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
        isThreeLine: record.notes != null || record.weatherCondition != null,
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: AppTheme.warningRed),
          onPressed: onDelete,
          tooltip: 'Eliminar',
        ),
      ),
    );
  }
}
