// 📚 IT Knowledge Base - Base de Conocimiento IT
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../../utils/constants.dart';
import '../../../../utils/storage_util.dart';

class ITKnowledgeBasePage extends StatefulWidget {
  const ITKnowledgeBasePage({Key? key}) : super(key: key);

  @override
  State<ITKnowledgeBasePage> createState() => _ITKnowledgeBasePageState();
}

class _ITKnowledgeBasePageState extends State<ITKnowledgeBasePage> with TickerProviderStateMixin {
  bool _isLoading = true;
  List<dynamic> _articles = [];
  List<dynamic> _faqs = [];
  String? _error;
  late TabController _tabController;
  
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    await Future.wait([
      _loadArticles(),
      _loadFaqs(),
    ]);
  }

  Future<void> _loadArticles() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final token = await StorageUtil.getToken();
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final response = await http.get(
        Uri.parse('${Constants.apiUrl}/it/knowledge-base/articles/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        setState(() {
          _articles = json.decode(response.body);
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Error al cargar artículos: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error de conexión: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadFaqs() async {
    try {
      final token = await StorageUtil.getToken();
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final response = await http.get(
        Uri.parse('${Constants.apiUrl}/it/knowledge-base/faqs/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        setState(() {
          _faqs = json.decode(response.body);
        });
      }
    } catch (e) {
      print('Error al cargar FAQs: $e');
    }
  }

  Future<void> _createArticle() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const _ArticleFormDialog(),
    );
    
    if (result == true) {
      _loadArticles();
    }
  }

  List<dynamic> get _filteredArticles {
    if (_searchQuery.isEmpty) return _articles;
    return _articles.where((article) {
      final title = article['title']?.toString().toLowerCase() ?? '';
      final content = article['content']?.toString().toLowerCase() ?? '';
      final tags = article['tags']?.toString().toLowerCase() ?? '';
      final query = _searchQuery.toLowerCase();
      
      return title.contains(query) || 
             content.contains(query) || 
             tags.contains(query);
    }).toList();
  }

  List<dynamic> get _filteredFaqs {
    if (_searchQuery.isEmpty) return _faqs;
    return _faqs.where((faq) {
      final question = faq['question']?.toString().toLowerCase() ?? '';
      final answer = faq['answer']?.toString().toLowerCase() ?? '';
      final query = _searchQuery.toLowerCase();
      
      return question.contains(query) || answer.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '📚 Base de Conocimiento',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 2,
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Actualizar',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              // Barra de búsqueda
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar en la base de conocimiento...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                  },
                ),
              ),
              // Tabs
              TabBar(
                controller: _tabController,
                tabs: [
                  Tab(text: 'Artículos (${_filteredArticles.length})'),
                  Tab(text: 'FAQs (${_filteredFaqs.length})'),
                  Tab(text: 'Populares'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildErrorState()
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildArticlesList(_filteredArticles),
                    _buildFaqsList(_filteredFaqs),
                    _buildPopularContent(),
                  ],
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createArticle,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Artículo'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Error al cargar contenido',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildArticlesList(List<dynamic> articles) {
    if (articles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.article_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'No hay artículos',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Crea el primer artículo de la base de conocimiento',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: articles.length,
        itemBuilder: (context, index) {
          final article = articles[index];
          return _buildArticleCard(article);
        },
      ),
    );
  }

  Widget _buildFaqsList(List<dynamic> faqs) {
    if (faqs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.help_outline,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'No hay FAQs',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Las preguntas frecuentes aparecerán aquí',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: faqs.length,
        itemBuilder: (context, index) {
          final faq = faqs[index];
          return _buildFaqCard(faq);
        },
      ),
    );
  }

  Widget _buildPopularContent() {
    // Simulación de contenido popular
    final popularItems = [
      {
        'title': 'Cómo configurar VPN corporativa',
        'views': 145,
        'type': 'article',
        'icon': Icons.vpn_key,
      },
      {
        'title': '¿Olvidé mi contraseña del dominio?',
        'views': 128,
        'type': 'faq',
        'icon': Icons.help,
      },
      {
        'title': 'Instalación de software corporativo',
        'views': 98,
        'type': 'article',
        'icon': Icons.download,
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: popularItems.length,
      itemBuilder: (context, index) {
        final item = popularItems[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                item['icon'] as IconData,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            title: Text(
              item['title'] as String,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('${item['views']} visualizaciones'),
            trailing: Chip(
              label: Text(
                item['type'] as String == 'article' ? 'Artículo' : 'FAQ',
              ),
              backgroundColor: item['type'] as String == 'article'
                  ? Colors.blue.withOpacity(0.1)
                  : Colors.green.withOpacity(0.1),
            ),
            onTap: () {
              // Navegar al contenido
            },
          ),
        );
      },
    );
  }

  Widget _buildArticleCard(Map<String, dynamic> article) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: () => _viewArticleDetails(article),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header del artículo
              Row(
                children: [
                  Expanded(
                    child: Text(
                      article['title'] ?? 'Sin título',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) => _handleArticleAction(value, article),
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'edit', child: Text('Editar')),
                      const PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              
              // Resumen del contenido
              if (article['summary'] != null)
                Text(
                  article['summary'],
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: 12),
              
              // Tags
              if (article['tags'] != null && article['tags'].isNotEmpty)
                Wrap(
                  spacing: 8,
                  children: (article['tags'] as List)
                      .map((tag) => Chip(
                            label: Text(
                              tag,
                              style: const TextStyle(fontSize: 10),
                            ),
                            backgroundColor: Colors.blue.withOpacity(0.1),
                          ))
                      .toList(),
                ),
              const SizedBox(height: 8),
              
              // Footer del artículo
              Row(
                children: [
                  Icon(Icons.person, size: 16, color: Theme.of(context).colorScheme.outline),
                  const SizedBox(width: 4),
                  Text(
                    article['author'] ?? 'Anónimo',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  Icon(Icons.visibility, size: 16, color: Theme.of(context).colorScheme.outline),
                  const SizedBox(width: 4),
                  Text(
                    '${article['views'] ?? 0} vistas',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(width: 16),
                  Text(
                    _formatDate(article['created_at']),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFaqCard(Map<String, dynamic> faq) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.withOpacity(0.1),
          child: const Icon(Icons.help, color: Colors.green),
        ),
        title: Text(
          faq['question'] ?? 'Sin pregunta',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  faq['answer'] ?? 'Sin respuesta',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () => _rateFaq(faq['id'], true),
                      icon: const Icon(Icons.thumb_up, size: 16),
                      label: Text('Útil (${faq['helpful_count'] ?? 0})'),
                    ),
                    const SizedBox(width: 16),
                    TextButton.icon(
                      onPressed: () => _rateFaq(faq['id'], false),
                      icon: const Icon(Icons.thumb_down, size: 16),
                      label: Text('No útil (${faq['not_helpful_count'] ?? 0})'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleArticleAction(String action, Map<String, dynamic> article) {
    switch (action) {
      case 'edit':
        // Implementar edición
        break;
      case 'delete':
        _deleteArticle(article['id']);
        break;
    }
  }

  Future<void> _deleteArticle(int articleId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar este artículo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final token = await StorageUtil.getToken();
        final headers = {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        };

        final response = await http.delete(
          Uri.parse('${Constants.apiUrl}/it/knowledge-base/articles/$articleId/'),
          headers: headers,
        );

        if (response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Artículo eliminado exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
          _loadArticles();
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al eliminar artículo: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _rateFaq(int faqId, bool helpful) async {
    try {
      final token = await StorageUtil.getToken();
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final body = json.encode({'helpful': helpful});

      await http.post(
        Uri.parse('${Constants.apiUrl}/it/knowledge-base/faqs/$faqId/rate/'),
        headers: headers,
        body: body,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gracias por tu valoración'),
          backgroundColor: Colors.green,
        ),
      );
      
      _loadFaqs();
    } catch (e) {
      print('Error al valorar FAQ: $e');
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'Sin fecha';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Fecha inválida';
    }
  }

  void _viewArticleDetails(Map<String, dynamic> article) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _ArticleDetailsPage(article: article),
      ),
    ).then((_) => _loadArticles());
  }
}

// Dialog para crear nuevo artículo
class _ArticleFormDialog extends StatefulWidget {
  const _ArticleFormDialog();

  @override
  State<_ArticleFormDialog> createState() => _ArticleFormDialogState();
}

class _ArticleFormDialogState extends State<_ArticleFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _summaryController = TextEditingController();
  final _contentController = TextEditingController();
  final _tagsController = TextEditingController();
  
  String _category = 'general';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _summaryController.dispose();
    _contentController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  Future<void> _submitArticle() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final token = await StorageUtil.getToken();
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final tags = _tagsController.text
          .split(',')
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toList();

      final body = json.encode({
        'title': _titleController.text.trim(),
        'summary': _summaryController.text.trim(),
        'content': _contentController.text.trim(),
        'category': _category,
        'tags': tags,
      });

      final response = await http.post(
        Uri.parse('${Constants.apiUrl}/it/knowledge-base/articles/'),
        headers: headers,
        body: body,
      );

      if (response.statusCode == 201) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Artículo creado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        throw Exception('Error al crear artículo: ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nuevo Artículo'),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.8,
        height: MediaQuery.of(context).size.height * 0.7,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Título
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Título *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value?.trim().isEmpty ?? true) {
                      return 'El título es requerido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Categoría
                DropdownButtonFormField<String>(
                  value: _category,
                  decoration: const InputDecoration(
                    labelText: 'Categoría',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'general', child: Text('General')),
                    DropdownMenuItem(value: 'hardware', child: Text('Hardware')),
                    DropdownMenuItem(value: 'software', child: Text('Software')),
                    DropdownMenuItem(value: 'network', child: Text('Redes')),
                    DropdownMenuItem(value: 'security', child: Text('Seguridad')),
                  ],
                  onChanged: (value) {
                    setState(() => _category = value!);
                  },
                ),
                const SizedBox(height: 16),

                // Resumen
                TextFormField(
                  controller: _summaryController,
                  decoration: const InputDecoration(
                    labelText: 'Resumen',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),

                // Contenido
                TextFormField(
                  controller: _contentController,
                  decoration: const InputDecoration(
                    labelText: 'Contenido *',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 6,
                  validator: (value) {
                    if (value?.trim().isEmpty ?? true) {
                      return 'El contenido es requerido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Tags
                TextFormField(
                  controller: _tagsController,
                  decoration: const InputDecoration(
                    labelText: 'Tags (separados por comas)',
                    border: OutlineInputBorder(),
                    hintText: 'windows, configuración, vpn',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submitArticle,
          child: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Crear Artículo'),
        ),
      ],
    );
  }
}

// Página de detalles del artículo
class _ArticleDetailsPage extends StatefulWidget {
  final Map<String, dynamic> article;

  const _ArticleDetailsPage({required this.article});

  @override
  State<_ArticleDetailsPage> createState() => _ArticleDetailsPageState();
}

class _ArticleDetailsPageState extends State<_ArticleDetailsPage> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _incrementViews();
  }

  Future<void> _incrementViews() async {
    try {
      final token = await StorageUtil.getToken();
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      await http.post(
        Uri.parse('${Constants.apiUrl}/it/knowledge-base/articles/${widget.article['id']}/view/'),
        headers: headers,
      );
    } catch (e) {
      print('Error al incrementar vistas: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.article['title'] ?? 'Artículo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // Implementar compartir
            },
          ),
          IconButton(
            icon: const Icon(Icons.bookmark_border),
            onPressed: () {
              // Implementar favoritos
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título
            Text(
              widget.article['title'] ?? 'Sin título',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            // Metadatos
            Row(
              children: [
                Icon(Icons.person, size: 16),
                const SizedBox(width: 4),
                Text(widget.article['author'] ?? 'Anónimo'),
                const SizedBox(width: 16),
                Icon(Icons.visibility, size: 16),
                const SizedBox(width: 4),
                Text('${widget.article['views'] ?? 0} vistas'),
                const SizedBox(width: 16),
                Icon(Icons.calendar_today, size: 16),
                const SizedBox(width: 4),
                Text(_formatDate(widget.article['created_at'])),
              ],
            ),
            const SizedBox(height: 16),

            // Tags
            if (widget.article['tags'] != null && widget.article['tags'].isNotEmpty)
              Wrap(
                spacing: 8,
                children: (widget.article['tags'] as List)
                    .map((tag) => Chip(
                          label: Text(tag),
                          backgroundColor: Colors.blue.withOpacity(0.1),
                        ))
                    .toList(),
              ),
            const SizedBox(height: 24),

            // Contenido
            Text(
              widget.article['content'] ?? 'Sin contenido',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),

            // Acciones
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    // Implementar "Me gusta"
                  },
                  icon: const Icon(Icons.thumb_up),
                  label: Text('Útil (${widget.article['likes'] ?? 0})'),
                ),
                const SizedBox(width: 16),
                OutlinedButton.icon(
                  onPressed: () {
                    // Implementar comentarios
                  },
                  icon: const Icon(Icons.comment),
                  label: Text('Comentarios (${widget.article['comments_count'] ?? 0})'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'Sin fecha';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Fecha inválida';
    }
  }
}
