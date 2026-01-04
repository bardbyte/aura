import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/models/document_model.dart';

/// Document processing service for RAG-based document chat
class DocumentService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final Uuid _uuid = const Uuid();

  /// Pick a document from the device
  Future<File?> pickDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) return null;

      final file = result.files.first;
      if (file.path == null) return null;

      return File(file.path!);
    } catch (e) {
      throw Exception('Failed to pick document: $e');
    }
  }

  /// Upload document to Supabase storage
  Future<String> uploadDocument(File file, String userId) async {
    try {
      final fileName = file.path.split('/').last;
      final extension = fileName.split('.').last;
      final storagePath = 'documents/$userId/${_uuid.v4()}.$extension';

      await _supabase.storage.from('documents').upload(
        storagePath,
        file,
        fileOptions: const FileOptions(cacheControl: '3600'),
      );

      return storagePath;
    } catch (e) {
      throw Exception('Failed to upload document: $e');
    }
  }

  /// Get public URL for a document
  String getDocumentUrl(String storagePath) {
    return _supabase.storage.from('documents').getPublicUrl(storagePath);
  }

  /// Process document and create embeddings via Edge Function
  Future<DocumentModel> processDocument({
    required File file,
    required String userId,
  }) async {
    try {
      // Upload the file first
      final storagePath = await uploadDocument(file, userId);

      // Create document record
      final fileName = file.path.split('/').last;
      final fileStats = await file.stat();

      final docId = _uuid.v4();
      final document = DocumentModel(
        id: docId,
        userId: userId,
        fileName: fileName,
        fileType: fileName.split('.').last,
        fileSize: fileStats.size,
        storageUrl: storagePath,
        status: DocumentStatus.processing,
        createdAt: DateTime.now(),
      );

      // Save to database
      await _supabase.from('documents').insert(document.toJson());

      // Process document via Edge Function (extract text, create embeddings)
      final response = await _supabase.functions.invoke(
        'process-document',
        body: {
          'document_id': docId,
          'storage_path': storagePath,
          'file_type': document.fileType,
        },
      );

      if (response.status != 200) {
        throw Exception('Document processing failed');
      }

      final data = response.data as Map<String, dynamic>;

      return document.copyWith(
        status: DocumentStatus.processed,
        pageCount: data['page_count'] as int?,
        extractedText: data['text_preview'] as String?,
        processedAt: DateTime.now(),
      );
    } catch (e) {
      throw Exception('Failed to process document: $e');
    }
  }

  /// Query document using RAG
  Future<String> queryDocument({
    required String documentId,
    required String query,
    required String region,
  }) async {
    try {
      final response = await _supabase.functions.invoke(
        'query-document',
        body: {
          'document_id': documentId,
          'query': query,
          'region': region,
        },
      );

      if (response.status != 200) {
        throw Exception('Query failed');
      }

      final data = response.data as Map<String, dynamic>;
      return data['answer'] as String? ?? 'No answer found';
    } catch (e) {
      throw Exception('Failed to query document: $e');
    }
  }

  /// Get user's documents
  Future<List<DocumentModel>> getUserDocuments(String userId) async {
    try {
      final response = await _supabase
          .from('documents')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => DocumentModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch documents: $e');
    }
  }

  /// Delete a document
  Future<void> deleteDocument(String documentId, String storagePath) async {
    try {
      // Delete from storage
      await _supabase.storage.from('documents').remove([storagePath]);

      // Delete from database (cascades to chunks)
      await _supabase.from('documents').delete().eq('id', documentId);
    } catch (e) {
      throw Exception('Failed to delete document: $e');
    }
  }
}

/// Document state
class DocumentState {
  final List<DocumentModel> documents;
  final DocumentModel? selectedDocument;
  final bool isLoading;
  final bool isProcessing;
  final String? error;

  const DocumentState({
    this.documents = const [],
    this.selectedDocument,
    this.isLoading = false,
    this.isProcessing = false,
    this.error,
  });

  DocumentState copyWith({
    List<DocumentModel>? documents,
    DocumentModel? selectedDocument,
    bool? isLoading,
    bool? isProcessing,
    String? error,
  }) {
    return DocumentState(
      documents: documents ?? this.documents,
      selectedDocument: selectedDocument ?? this.selectedDocument,
      isLoading: isLoading ?? this.isLoading,
      isProcessing: isProcessing ?? this.isProcessing,
      error: error,
    );
  }
}

/// Document state notifier
class DocumentNotifier extends StateNotifier<DocumentState> {
  final DocumentService _documentService;
  final String userId;

  DocumentNotifier({
    required DocumentService documentService,
    required this.userId,
  })  : _documentService = documentService,
        super(const DocumentState()) {
    loadDocuments();
  }

  Future<void> loadDocuments() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final documents = await _documentService.getUserDocuments(userId);
      state = state.copyWith(
        documents: documents,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<DocumentModel?> uploadAndProcessDocument() async {
    state = state.copyWith(isProcessing: true, error: null);

    try {
      final file = await _documentService.pickDocument();
      if (file == null) {
        state = state.copyWith(isProcessing: false);
        return null;
      }

      final document = await _documentService.processDocument(
        file: file,
        userId: userId,
      );

      state = state.copyWith(
        documents: [document, ...state.documents],
        selectedDocument: document,
        isProcessing: false,
      );

      return document;
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        error: e.toString(),
      );
      return null;
    }
  }

  void selectDocument(DocumentModel document) {
    state = state.copyWith(selectedDocument: document);
  }

  void clearSelection() {
    state = state.copyWith(selectedDocument: null);
  }

  Future<void> deleteDocument(DocumentModel document) async {
    try {
      await _documentService.deleteDocument(
        document.id,
        document.storageUrl!,
      );

      state = state.copyWith(
        documents: state.documents.where((d) => d.id != document.id).toList(),
        selectedDocument: state.selectedDocument?.id == document.id
            ? null
            : state.selectedDocument,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

/// Provider for document service
final documentServiceProvider = Provider<DocumentService>((ref) {
  return DocumentService();
});

/// Provider for document state
final documentProvider = StateNotifierProvider.family<DocumentNotifier, DocumentState, String>(
  (ref, userId) {
    return DocumentNotifier(
      documentService: ref.watch(documentServiceProvider),
      userId: userId,
    );
  },
);
