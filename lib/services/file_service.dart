import 'dart:io' if (dart.library.io) 'dart:io';
import 'dart:html' as html if (dart.library.html) 'dart:html';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:csv/csv.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart'
    if (dart.library.io) 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../services/auth_service.dart';

class FileService {
  static FileService? _instance;
  static FileService get instance => _instance ??= FileService._();

  FileService._();

  SupabaseClient get _client => SupabaseService.instance.client;

  /// Upload file to Supabase Storage
  Future<String> uploadFile({
    required String bucketName,
    required String filePath,
    required Uint8List fileBytes,
    String? fileName,
  }) async {
    try {
      final userId = AuthService.instance.userId;
      if (userId == null) throw Exception('No authenticated user');

      final finalFileName =
          fileName ?? DateTime.now().millisecondsSinceEpoch.toString();
      final fullPath = '$userId/$finalFileName';

      await _client.storage.from(bucketName).uploadBinary(fullPath, fileBytes);

      // Get public URL
      final url = _client.storage.from(bucketName).getPublicUrl(fullPath);

      return url;
    } catch (error) {
      throw Exception('File upload failed: $error');
    }
  }

  /// Download file from Supabase Storage
  Future<Uint8List> downloadFile({
    required String bucketName,
    required String filePath,
  }) async {
    try {
      final response =
          await _client.storage.from(bucketName).download(filePath);

      return response;
    } catch (error) {
      throw Exception('File download failed: $error');
    }
  }

  /// Delete file from Supabase Storage
  Future<void> deleteFile({
    required String bucketName,
    required String filePath,
  }) async {
    try {
      await _client.storage.from(bucketName).remove([filePath]);
    } catch (error) {
      throw Exception('File deletion failed: $error');
    }
  }

  /// Pick file from device
  Future<PlatformFile?> pickFile({
    List<String>? allowedExtensions,
    FileType fileType = FileType.any,
  }) async {
    try {
      // Request storage permission on mobile
      if (!kIsWeb) {
        final hasPermission = await _requestStoragePermission();
        if (!hasPermission) {
          throw Exception('Storage permission denied');
        }
      }

      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: fileType,
        allowedExtensions: allowedExtensions,
        allowMultiple: false,
      );

      return result?.files.first;
    } catch (error) {
      throw Exception('File picker failed: $error');
    }
  }

  /// Export sheet data to CSV
  Future<void> exportToCSV({
    required List<List<dynamic>> data,
    required String fileName,
  }) async {
    try {
      final csvData = const ListToCsvConverter().convert(data);

      if (kIsWeb) {
        // Web download
        final bytes = utf8.encode(csvData);
        final blob = html.Blob([bytes]);
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)
          ..setAttribute("download", "$fileName.csv")
          ..click();
        html.Url.revokeObjectUrl(url);
      } else {
        // Mobile/Desktop save
        final directory = await getApplicationDocumentsDirectory();
        final file = File('${directory.path}/$fileName.csv');
        await file.writeAsString(csvData);
      }
    } catch (error) {
      throw Exception('CSV export failed: $error');
    }
  }

  /// Import CSV data
  Future<List<List<dynamic>>> importFromCSV(PlatformFile file) async {
    try {
      String csvContent;

      if (kIsWeb) {
        if (file.bytes == null) throw Exception('No file data available');
        csvContent = utf8.decode(file.bytes!);
      } else {
        if (file.path == null) throw Exception('No file path available');
        final fileHandle = File(file.path!);
        csvContent = await fileHandle.readAsString();
      }

      final csvData = const CsvToListConverter().convert(csvContent);
      return csvData;
    } catch (error) {
      throw Exception('CSV import failed: $error');
    }
  }

  /// Export sheet data to Excel-compatible format
  Future<void> exportToExcel({
    required List<List<dynamic>> data,
    required String fileName,
  }) async {
    try {
      // For now, export as CSV which Excel can open
      // In future, could use excel package for true .xlsx format
      await exportToCSV(data: data, fileName: fileName);
    } catch (error) {
      throw Exception('Excel export failed: $error');
    }
  }

  /// Save file to device storage
  Future<void> saveFile({
    required String content,
    required String fileName,
  }) async {
    try {
      if (kIsWeb) {
        final bytes = utf8.encode(content);
        final blob = html.Blob([bytes]);
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)
          ..setAttribute("download", fileName)
          ..click();
        html.Url.revokeObjectUrl(url);
      } else {
        final hasPermission = await _requestStoragePermission();
        if (!hasPermission) {
          throw Exception('Storage permission denied');
        }

        final directory = await getApplicationDocumentsDirectory();
        final file = File('${directory.path}/$fileName');
        await file.writeAsString(content);
      }
    } catch (error) {
      throw Exception('File save failed: $error');
    }
  }

  /// Request storage permission on mobile
  Future<bool> _requestStoragePermission() async {
    if (kIsWeb) return true;

    try {
      if (Platform.isAndroid) {
        final status = await Permission.storage.request();
        return status.isGranted;
      }
      return true; // iOS handles permissions automatically
    } catch (error) {
      return false;
    }
  }

  /// Get file info and create database record
  Future<Map<String, dynamic>> createFileAttachment({
    required String fileName,
    required String filePath,
    required int fileSize,
    required String mimeType,
    String? sheetId,
    String? rowId,
    String? noteId,
  }) async {
    try {
      final userId = AuthService.instance.userId;
      if (userId == null) throw Exception('No authenticated user');

      final response = await _client
          .from('file_attachments')
          .insert({
            'file_name': fileName,
            'file_path': filePath,
            'file_size': fileSize,
            'mime_type': mimeType,
            'uploaded_by': userId,
            'sheet_id': sheetId,
            'row_id': rowId,
            'note_id': noteId,
          })
          .select()
          .single();

      return response;
    } catch (error) {
      throw Exception('Failed to create file attachment record: $error');
    }
  }

  /// Get file attachments for a sheet
  Future<List<Map<String, dynamic>>> getFileAttachments({
    String? sheetId,
    String? rowId,
    String? noteId,
  }) async {
    try {
      var query = _client.from('file_attachments').select();

      if (sheetId != null) query = query.eq('sheet_id', sheetId);
      if (rowId != null) query = query.eq('row_id', rowId);
      if (noteId != null) query = query.eq('note_id', noteId);

      final response = await query.order('created_at', ascending: false);
      return response.cast<Map<String, dynamic>>();
    } catch (error) {
      throw Exception('Failed to get file attachments: $error');
    }
  }

  /// Delete file attachment
  Future<void> deleteFileAttachment(String attachmentId) async {
    try {
      // First get the file info
      final attachment = await _client
          .from('file_attachments')
          .select()
          .eq('id', attachmentId)
          .single();

      // Delete from storage
      await deleteFile(
        bucketName: 'sheet-files',
        filePath: attachment['file_path'],
      );

      // Delete database record
      await _client.from('file_attachments').delete().eq('id', attachmentId);
    } catch (error) {
      throw Exception('Failed to delete file attachment: $error');
    }
  }
}
