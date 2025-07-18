// 📚 IT Management Module - Knowledge Base Domain Entity
// Entidad para base de conocimiento de procesos y fallas comunes de TI

import 'package:equatable/equatable.dart';

/// Categorías de conocimiento
enum KnowledgeCategory {
  hardware,
  software,
  network,
  server,
  security,
  troubleshooting,
  configuration,
  process,
  documentation,
  bestPractices
}

/// Tipos de artículo
enum ArticleType {
  procedure,
  troubleshoot,
  configuration,
  faq,
  guide,
  checklist,
  solution,
  documentation
}

/// Niveles de dificultad
enum DifficultyLevel {
  beginner,
  intermediate,
  advanced,
  expert
}

/// Prioridad del artículo
enum ArticlePriority {
  low,
  medium,
  high,
  critical
}

/// Entidad principal de la base de conocimiento
class ITKnowledgeBase extends Equatable {
  final String id;
  final String title;
  final String summary;
  final String content;
  final KnowledgeCategory category;
  final ArticleType type;
  final DifficultyLevel difficulty;
  final ArticlePriority priority;
  final List<String> tags;
  final List<String> relatedAssetTypes;
  final List<KnowledgeStep> steps;
  final List<KnowledgeAttachment> attachments;
  final List<String> relatedArticleIds;
  final String authorId;
  final String authorName;
  final List<String> reviewerIds;
  final bool isApproved;
  final bool isPublished;
  final bool isFeatured;
  final int viewCount;
  final double rating;
  final int ratingCount;
  final List<KnowledgeComment> comments;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastReviewedAt;
  final DateTime? publishedAt;
  final String? version;

  const ITKnowledgeBase({
    required this.id,
    required this.title,
    required this.summary,
    required this.content,
    required this.category,
    required this.type,
    required this.difficulty,
    required this.priority,
    this.tags = const [],
    this.relatedAssetTypes = const [],
    this.steps = const [],
    this.attachments = const [],
    this.relatedArticleIds = const [],
    required this.authorId,
    required this.authorName,
    this.reviewerIds = const [],
    this.isApproved = false,
    this.isPublished = false,
    this.isFeatured = false,
    this.viewCount = 0,
    this.rating = 0.0,
    this.ratingCount = 0,
    this.comments = const [],
    this.metadata = const {},
    required this.createdAt,
    required this.updatedAt,
    this.lastReviewedAt,
    this.publishedAt,
    this.version,
  });

  /// Factory para crear un procedimiento
  factory ITKnowledgeBase.procedure({
    required String id,
    required String title,
    required String summary,
    required String content,
    required KnowledgeCategory category,
    required List<KnowledgeStep> steps,
    required String authorId,
    required String authorName,
    List<String> tags = const [],
    DifficultyLevel difficulty = DifficultyLevel.intermediate,
    ArticlePriority priority = ArticlePriority.medium,
  }) {
    return ITKnowledgeBase(
      id: id,
      title: title,
      summary: summary,
      content: content,
      category: category,
      type: ArticleType.procedure,
      difficulty: difficulty,
      priority: priority,
      tags: tags,
      steps: steps,
      authorId: authorId,
      authorName: authorName,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      version: '1.0',
    );
  }

  /// Factory para crear una guía de solución de problemas
  factory ITKnowledgeBase.troubleshootGuide({
    required String id,
    required String title,
    required String problemDescription,
    required String solution,
    required List<KnowledgeStep> diagnosticSteps,
    required String authorId,
    required String authorName,
    List<String> symptoms = const [],
    List<String> relatedAssetTypes = const [],
    DifficultyLevel difficulty = DifficultyLevel.intermediate,
    ArticlePriority priority = ArticlePriority.high,
  }) {
    return ITKnowledgeBase(
      id: id,
      title: title,
      summary: problemDescription,
      content: solution,
      category: KnowledgeCategory.troubleshooting,
      type: ArticleType.troubleshoot,
      difficulty: difficulty,
      priority: priority,
      tags: symptoms,
      relatedAssetTypes: relatedAssetTypes,
      steps: diagnosticSteps,
      authorId: authorId,
      authorName: authorName,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      version: '1.0',
    );
  }

  /// Factory para crear una configuración de servidor
  factory ITKnowledgeBase.serverConfiguration({
    required String id,
    required String title,
    required String configurationDetails,
    required List<KnowledgeStep> configSteps,
    required String authorId,
    required String authorName,
    List<String> serverTypes = const [],
    List<String> softwareVersions = const [],
    DifficultyLevel difficulty = DifficultyLevel.advanced,
  }) {
    return ITKnowledgeBase(
      id: id,
      title: title,
      summary: 'Configuración de servidor: $title',
      content: configurationDetails,
      category: KnowledgeCategory.server,
      type: ArticleType.configuration,
      difficulty: difficulty,
      priority: ArticlePriority.high,
      tags: [...serverTypes, ...softwareVersions],
      steps: configSteps,
      authorId: authorId,
      authorName: authorName,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      version: '1.0',
    );
  }

  /// Copia con modificaciones
  ITKnowledgeBase copyWith({
    String? id,
    String? title,
    String? summary,
    String? content,
    KnowledgeCategory? category,
    ArticleType? type,
    DifficultyLevel? difficulty,
    ArticlePriority? priority,
    List<String>? tags,
    List<String>? relatedAssetTypes,
    List<KnowledgeStep>? steps,
    List<KnowledgeAttachment>? attachments,
    List<String>? relatedArticleIds,
    String? authorId,
    String? authorName,
    List<String>? reviewerIds,
    bool? isApproved,
    bool? isPublished,
    bool? isFeatured,
    int? viewCount,
    double? rating,
    int? ratingCount,
    List<KnowledgeComment>? comments,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastReviewedAt,
    DateTime? publishedAt,
    String? version,
  }) {
    return ITKnowledgeBase(
      id: id ?? this.id,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      content: content ?? this.content,
      category: category ?? this.category,
      type: type ?? this.type,
      difficulty: difficulty ?? this.difficulty,
      priority: priority ?? this.priority,
      tags: tags ?? this.tags,
      relatedAssetTypes: relatedAssetTypes ?? this.relatedAssetTypes,
      steps: steps ?? this.steps,
      attachments: attachments ?? this.attachments,
      relatedArticleIds: relatedArticleIds ?? this.relatedArticleIds,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      reviewerIds: reviewerIds ?? this.reviewerIds,
      isApproved: isApproved ?? this.isApproved,
      isPublished: isPublished ?? this.isPublished,
      isFeatured: isFeatured ?? this.isFeatured,
      viewCount: viewCount ?? this.viewCount,
      rating: rating ?? this.rating,
      ratingCount: ratingCount ?? this.ratingCount,
      comments: comments ?? this.comments,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      publishedAt: publishedAt ?? this.publishedAt,
      version: version ?? this.version,
    );
  }

  /// Verificar si el artículo está desactualizado (más de 6 meses sin revisión)
  bool get isOutdated {
    final lastReview = lastReviewedAt ?? updatedAt;
    return DateTime.now().difference(lastReview).inDays > 180;
  }

  /// Obtener la calificación promedio formateada
  String get formattedRating {
    if (ratingCount == 0) return 'Sin calificaciones';
    return '${rating.toStringAsFixed(1)} ($ratingCount valoraciones)';
  }

  /// Verificar si el artículo es popular (más de 100 vistas)
  bool get isPopular => viewCount > 100;

  /// Obtener el tiempo estimado de lectura en minutos
  int get estimatedReadingTime {
    const wordsPerMinute = 200;
    final wordCount = content.split(' ').length + 
                     steps.fold(0, (sum, step) => sum + step.description.split(' ').length);
    return (wordCount / wordsPerMinute).ceil();
  }

  @override
  List<Object?> get props => [
        id,
        title,
        summary,
        content,
        category,
        type,
        difficulty,
        priority,
        tags,
        relatedAssetTypes,
        steps,
        attachments,
        relatedArticleIds,
        authorId,
        authorName,
        reviewerIds,
        isApproved,
        isPublished,
        isFeatured,
        viewCount,
        rating,
        ratingCount,
        comments,
        metadata,
        createdAt,
        updatedAt,
        lastReviewedAt,
        publishedAt,
        version,
      ];

  @override
  String toString() {
    return 'ITKnowledgeBase(id: $id, title: $title, category: $category, type: $type)';
  }
}

/// Paso de un procedimiento o guía
class KnowledgeStep extends Equatable {
  final String id;
  final int order;
  final String title;
  final String description;
  final List<String> imageUrls;
  final List<String> codeSnippets;
  final Map<String, String> commands;
  final List<String> warnings;
  final List<String> tips;
  final bool isOptional;
  final String? expectedResult;

  const KnowledgeStep({
    required this.id,
    required this.order,
    required this.title,
    required this.description,
    this.imageUrls = const [],
    this.codeSnippets = const [],
    this.commands = const {},
    this.warnings = const [],
    this.tips = const [],
    this.isOptional = false,
    this.expectedResult,
  });

  @override
  List<Object?> get props => [
        id,
        order,
        title,
        description,
        imageUrls,
        codeSnippets,
        commands,
        warnings,
        tips,
        isOptional,
        expectedResult,
      ];
}

/// Archivo adjunto a un artículo
class KnowledgeAttachment extends Equatable {
  final String id;
  final String fileName;
  final String fileUrl;
  final String fileType;
  final int fileSize;
  final String description;
  final DateTime uploadedAt;

  const KnowledgeAttachment({
    required this.id,
    required this.fileName,
    required this.fileUrl,
    required this.fileType,
    required this.fileSize,
    required this.description,
    required this.uploadedAt,
  });

  @override
  List<Object?> get props => [
        id,
        fileName,
        fileUrl,
        fileType,
        fileSize,
        description,
        uploadedAt,
      ];
}

/// Comentario en un artículo
class KnowledgeComment extends Equatable {
  final String id;
  final String authorId;
  final String authorName;
  final String content;
  final double? rating;
  final DateTime createdAt;
  final bool isApproved;

  const KnowledgeComment({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.content,
    this.rating,
    required this.createdAt,
    this.isApproved = false,
  });

  @override
  List<Object?> get props => [
        id,
        authorId,
        authorName,
        content,
        rating,
        createdAt,
        isApproved,
      ];
}
