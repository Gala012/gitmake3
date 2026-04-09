import '../db_gif_make3/db_gif_make3_entity.dart';
import '../pages/export_preview/export_preview_view.dart';

Future<void> showExportResultSheet({required ExportRecord record}) async {
  ExportPreviewView.open(record);
}
