/// Document model for RAG document chat
class DocumentModel {
  final String id;
  final String userId;
  final String fileName;
  final String fileType;
  final int fileSize;
  final String? storageUrl;
  final DocumentStatus status;
  final int? pageCount;
  final String? extractedText;
  final List<DocumentChunk>? chunks;
  final DateTime createdAt;
  final DateTime? processedAt;

  DocumentModel({
    required this.id,
    required this.userId,
    required this.fileName,
    required this.fileType,
    required this.fileSize,
    this.storageUrl,
    this.status = DocumentStatus.pending,
    this.pageCount,
    this.extractedText,
    this.chunks,
    required this.createdAt,
    this.processedAt,
  });

  bool get isProcessed => status == DocumentStatus.processed;
  bool get hasError => status == DocumentStatus.error;

  String get formattedSize {
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1024 * 1024) return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  DocumentModel copyWith({
    String? id,
    String? userId,
    String? fileName,
    String? fileType,
    int? fileSize,
    String? storageUrl,
    DocumentStatus? status,
    int? pageCount,
    String? extractedText,
    List<DocumentChunk>? chunks,
    DateTime? createdAt,
    DateTime? processedAt,
  }) {
    return DocumentModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      fileName: fileName ?? this.fileName,
      fileType: fileType ?? this.fileType,
      fileSize: fileSize ?? this.fileSize,
      storageUrl: storageUrl ?? this.storageUrl,
      status: status ?? this.status,
      pageCount: pageCount ?? this.pageCount,
      extractedText: extractedText ?? this.extractedText,
      chunks: chunks ?? this.chunks,
      createdAt: createdAt ?? this.createdAt,
      processedAt: processedAt ?? this.processedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'file_name': fileName,
      'file_type': fileType,
      'file_size': fileSize,
      'storage_url': storageUrl,
      'status': status.name,
      'page_count': pageCount,
      'extracted_text': extractedText,
      'created_at': createdAt.toIso8601String(),
      'processed_at': processedAt?.toIso8601String(),
    };
  }

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      fileName: json['file_name'] as String,
      fileType: json['file_type'] as String,
      fileSize: json['file_size'] as int,
      storageUrl: json['storage_url'] as String?,
      status: DocumentStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => DocumentStatus.pending,
      ),
      pageCount: json['page_count'] as int?,
      extractedText: json['extracted_text'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      processedAt: json['processed_at'] != null
          ? DateTime.parse(json['processed_at'] as String)
          : null,
    );
  }
}

enum DocumentStatus {
  pending,
  processing,
  processed,
  error,
}

/// Document chunk for vector storage
class DocumentChunk {
  final String id;
  final String documentId;
  final int chunkIndex;
  final String content;
  final List<double>? embedding;
  final Map<String, dynamic>? metadata;

  DocumentChunk({
    required this.id,
    required this.documentId,
    required this.chunkIndex,
    required this.content,
    this.embedding,
    this.metadata,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'document_id': documentId,
      'chunk_index': chunkIndex,
      'content': content,
      'embedding': embedding,
      'metadata': metadata,
    };
  }

  factory DocumentChunk.fromJson(Map<String, dynamic> json) {
    return DocumentChunk(
      id: json['id'] as String,
      documentId: json['document_id'] as String,
      chunkIndex: json['chunk_index'] as int,
      content: json['content'] as String,
      embedding: json['embedding'] != null
          ? (json['embedding'] as List).cast<double>()
          : null,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }
}
