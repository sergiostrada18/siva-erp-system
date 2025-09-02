// 📚 IT Management Module - IT Knowledge Base Repository Interface
// Contrato del repositorio para gestión de base de conocimiento

import 'package:dartz/dartz.dart';
import '../entities/it_knowledge_base.dart';
import '../../core/failure.dart';

/// Contrato del repositorio de base de conocimiento IT
abstract class ITKnowledgeBaseRepository {
  /// Obtener todos los artículos
  Future<Either<ITFailure, List<ITKnowledgeBase>>> getAllArticles();

  /// Obtener artículo por ID
  Future<Either<ITFailure, ITKnowledgeBase?>> getArticleById(String id);

  /// Obtener artículos por categoría
  Future<Either<ITFailure, List<ITKnowledgeBase>>> getArticlesByCategory(KnowledgeCategory category);

  /// Obtener artículos por tipo
  Future<Either<ITFailure, List<ITKnowledgeBase>>> getArticlesByType(ArticleType type);

  /// Obtener artículos por nivel de dificultad
  Future<Either<ITFailure, List<ITKnowledgeBase>>> getArticlesByDifficulty(DifficultyLevel difficulty);

  /// Obtener artículos publicados
  Future<Either<ITFailure, List<ITKnowledgeBase>>> getPublishedArticles();

  /// Obtener artículos destacados
  Future<Either<ITFailure, List<ITKnowledgeBase>>> getFeaturedArticles();

  /// Obtener artículos populares
  Future<Either<ITFailure, List<ITKnowledgeBase>>> getPopularArticles(int limit);

  /// Obtener artículos recientes
  Future<Either<ITFailure, List<ITKnowledgeBase>>> getRecentArticles(int limit);

  /// Obtener artículos por autor
  Future<Either<ITFailure, List<ITKnowledgeBase>>> getArticlesByAuthor(String authorId);

  /// Crear nuevo artículo
  Future<Either<ITFailure, ITKnowledgeBase>> createArticle(ITKnowledgeBase article);

  /// Actualizar artículo existente
  Future<Either<ITFailure, ITKnowledgeBase>> updateArticle(String id, ITKnowledgeBase article);

  /// Eliminar artículo
  Future<Either<ITFailure, void>> deleteArticle(String id);

  /// Publicar artículo
  Future<Either<ITFailure, ITKnowledgeBase>> publishArticle(
    String articleId,
    String publishedBy,
  );

  /// Despublicar artículo
  Future<Either<ITFailure, ITKnowledgeBase>> unpublishArticle(
    String articleId,
    String reason,
  );

  /// Aprobar artículo
  Future<Either<ITFailure, ITKnowledgeBase>> approveArticle(
    String articleId,
    String reviewerId,
  );

  /// Destacar artículo
  Future<Either<ITFailure, ITKnowledgeBase>> featureArticle(String articleId);

  /// Quitar destaque del artículo
  Future<Either<ITFailure, ITKnowledgeBase>> unfeatureArticle(String articleId);

  /// Incrementar contador de vistas
  Future<Either<ITFailure, ITKnowledgeBase>> incrementViewCount(String articleId);

  /// Calificar artículo
  Future<Either<ITFailure, ITKnowledgeBase>> rateArticle(
    String articleId,
    double rating,
    String userId,
  );

  /// Agregar comentario al artículo
  Future<Either<ITFailure, ITKnowledgeBase>> addComment(
    String articleId,
    KnowledgeComment comment,
  );

  /// Aprobar comentario
  Future<Either<ITFailure, ITKnowledgeBase>> approveComment(
    String articleId,
    String commentId,
  );

  /// Agregar archivo adjunto
  Future<Either<ITFailure, ITKnowledgeBase>> addAttachment(
    String articleId,
    KnowledgeAttachment attachment,
  );

  /// Buscar artículos por texto
  Future<Either<ITFailure, List<ITKnowledgeBase>>> searchArticles(String query);

  /// Buscar artículos por tags
  Future<Either<ITFailure, List<ITKnowledgeBase>>> searchByTags(List<String> tags);

  /// Obtener artículos relacionados
  Future<Either<ITFailure, List<ITKnowledgeBase>>> getRelatedArticles(
    String articleId,
    int limit,
  );

  /// Obtener artículos por tipo de activo
  Future<Either<ITFailure, List<ITKnowledgeBase>>> getArticlesByAssetType(String assetType);

  /// Obtener artículos desactualizados
  Future<Either<ITFailure, List<ITKnowledgeBase>>> getOutdatedArticles();

  /// Obtener artículos pendientes de revisión
  Future<Either<ITFailure, List<ITKnowledgeBase>>> getArticlesPendingReview();

  /// Obtener estadísticas de la base de conocimiento
  Future<Either<ITFailure, Map<String, dynamic>>> getKnowledgeBaseStatistics();

  /// Obtener métricas de uso por categoría
  Future<Either<ITFailure, Map<String, dynamic>>> getCategoryUsageMetrics(
    DateTime startDate,
    DateTime endDate,
  );

  /// Obtener métricas de autor
  Future<Either<ITFailure, Map<String, dynamic>>> getAuthorMetrics(
    String authorId,
    DateTime startDate,
    DateTime endDate,
  );

  /// Exportar artículos a archivo
  Future<Either<ITFailure, String>> exportArticlesToFile(
    List<String> articleIds,
    String format, // 'pdf', 'word', 'html'
  );

  /// Importar artículos desde archivo
  Future<Either<ITFailure, List<ITKnowledgeBase>>> importArticlesFromFile(
    String filePath,
    String importedBy,
  );

  /// Generar reporte de uso
  Future<Either<ITFailure, String>> generateUsageReport(
    DateTime startDate,
    DateTime endDate,
    String format,
  );

  /// Obtener artículos más útiles (mejor calificados)
  Future<Either<ITFailure, List<ITKnowledgeBase>>> getMostHelpfulArticles(int limit);

  /// Obtener sugerencias de artículos basadas en tickets
  Future<Either<ITFailure, List<ITKnowledgeBase>>> getSuggestedArticlesForTicket(
    String ticketId,
  );

  /// Crear nueva versión del artículo
  Future<Either<ITFailure, ITKnowledgeBase>> createNewVersion(
    String articleId,
    ITKnowledgeBase updatedArticle,
    String versionNotes,
  );

  /// Obtener historial de versiones
  Future<Either<ITFailure, List<ITKnowledgeBase>>> getVersionHistory(String articleId);

  /// Obtener trending articles (más vistos recientemente)
  Future<Either<ITFailure, List<ITKnowledgeBase>>> getTrendingArticles(
    int daysBack,
    int limit,
  );
}
