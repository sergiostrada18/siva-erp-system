"""
🤖 GitHub Copilot Code Templates
📋 REF: DEVELOPMENT_STANDARDS.md

Plantillas de código que GitHub Copilot debe usar para mantener consistencia
"""

# ============================================================================
# FRONTEND (DART/FLUTTER) TEMPLATES
# ============================================================================

DART_MODEL_TEMPLATE = """
// 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & ID Mapping
// ⚠️  CRÍTICO: Mapear _id a id, NO usar códigos de entidad para navegación
class {ModelName} {{
  final String id;              // ← MongoDB _id from backend
  final String {entityId};      // ← Human readable code
  final String name;
  // ... other fields

  {ModelName}({{
    required this.id,
    required this.{entityId},
    required this.name,
  }});

  factory {ModelName}.fromJson(Map<String, dynamic> json) {{
    return {ModelName}(
      // 📋 REF: API_INTEGRATION_GUIDE.md - ID Mapping Convention
      id: json['_id'] ?? json['id'],                    // ✅ MongoDB ObjectId
      {entityId}: json['{entity_id}'],                  // ✅ Human code
      name: json['name'],
    );
  }}

  Map<String, dynamic> toJson() {{
    return {{
      '_id': id,
      '{entity_id}': {entityId},
      'name': name,
    }};
  }}
}}
"""

DART_SCREEN_TEMPLATE = """
// 📋 REF: API_INTEGRATION_GUIDE.md - Navigation Patterns & UI Standards
// ⚠️  IMPORTANTE: Usar .id para navegación, NO códigos human-readable
class {ScreenName} extends StatefulWidget {{
  @override
  _{ScreenName}State createState() => _{ScreenName}State();
}}

class _{ScreenName}State extends State<{ScreenName}> {{
  // 📋 REF: API_INTEGRATION_GUIDE.md - State Management
  List<{ModelName}> items = [];
  bool isLoading = true;

  @override
  void initState() {{
    super.initState();
    _loadData();
  }}

  Future<void> _loadData() async {{
    try {{
      // 📋 REF: API_INTEGRATION_GUIDE.md - API Service Integration
      final data = await ApiService.get{ModelName}s();
      setState(() {{
        items = data;
        isLoading = false;
      }});
    }} catch (e) {{
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }}
  }}

  void _navigateToDetail({ModelName} item) {{
    // 📋 REF: API_INTEGRATION_GUIDE.md - Navigation Patterns
    // ✅ SIEMPRE usar .id para navegación, NO .{entityId}
    context.go('/dashboard/{module}/detail/${{item.id}}');
  }}

  @override
  Widget build(BuildContext context) {{
    return Scaffold(
      appBar: AppBar(
        title: Text('{ScreenTitle}'),
        backgroundColor: AppColors.primary,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : _buildContent(),
    );
  }}

  Widget _buildContent() {{
    // 📋 REF: DEVELOPMENT_STANDARDS.md - UI Components
    return Container(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // Implementation here
        ],
      ),
    );
  }}
}}
"""

DART_SERVICE_TEMPLATE = """
// 📋 REF: API_INTEGRATION_GUIDE.md - API Conventions & Authentication
// 🔐 Incluir headers de autorización en requests protegidos
class {ServiceName} {{
  static const String baseUrl = 'http://localhost:8000/api/v1';

  static Future<List<{ModelName}>> get{ModelName}s() async {{
    // 📋 REF: API_INTEGRATION_GUIDE.md - Authentication Headers
    final response = await http.get(
      Uri.parse('$baseUrl/{endpoint}'),
      headers: {{
        'Authorization': 'Bearer ${{await _getToken()}}',
        'Content-Type': 'application/json',
      }},
    );

    if (response.statusCode == 200) {{
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => {ModelName}.fromJson(item)).toList();
    }} else {{
      throw Exception('Failed to load {module}');
    }}
  }}

  static Future<{ModelName}> get{ModelName}(String id) async {{
    // 📋 REF: API_INTEGRATION_GUIDE.md - ID Usage in URLs
    // ⚠️  IMPORTANTE: id debe ser MongoDB ObjectId (_id)
    final response = await http.get(
      Uri.parse('$baseUrl/{endpoint}/$id'),
      headers: {{
        'Authorization': 'Bearer ${{await _getToken()}}',
        'Content-Type': 'application/json',
      }},
    );

    if (response.statusCode == 200) {{
      return {ModelName}.fromJson(json.decode(response.body));
    }} else {{
      throw Exception('Failed to load {module} details');
    }}
  }}

  static Future<String?> _getToken() async {{
    // Implementation for token retrieval
    return null;
  }}
}}
"""

# ============================================================================
# BACKEND (PYTHON/FASTAPI) TEMPLATES  
# ============================================================================

PYTHON_ENDPOINT_TEMPLATE = """
# 📋 REF: API_INTEGRATION_GUIDE.md - Endpoint Standards
# ⚠️  IMPORTANTE: Siempre usar _id para operaciones CRUD

@router.get("/{endpoint}")
async def get_{entities}(
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    \"\"\"
    🔍 Lista todas las entidades {entity}
    📋 REF: API_INTEGRATION_GUIDE.md - {Module} Endpoints
    \"\"\"
    try:
        {entities} = db.query({ModelName}).all()
        return [serialize_{entity}({entity}) for {entity} in {entities}]
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/{endpoint}/{{item_id}}")
async def get_{entity}(
    item_id: str,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    \"\"\"
    🔍 Obtiene detalle de {entity} por ID
    📋 REF: API_INTEGRATION_GUIDE.md - {Module} Endpoints
    
    Args:
        item_id: MongoDB ObjectId (_id), NO {entity}_id code
    \"\"\"
    try:
        {entity} = db.query({ModelName}).filter({ModelName}.id == item_id).first()
        if not {entity}:
            raise HTTPException(status_code=404, detail="{Entity} not found")
        return serialize_{entity}({entity})
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# 📋 REF: API_INTEGRATION_GUIDE.md - Response Structure  
# ✅ Incluir tanto _id como código human-readable
def serialize_{entity}({entity}):
    \"\"\"Serializa {entity} para respuesta JSON\"\"\"
    return {{
        "_id": str({entity}.id),          # ← MongoDB ObjectId
        "{entity}_id": {entity}.code,     # ← Código human-readable
        "name": {entity}.name,
        "created_at": {entity}.created_at.isoformat() if {entity}.created_at else None,
        "updated_at": {entity}.updated_at.isoformat() if {entity}.updated_at else None,
        # ... otros campos
    }}
"""

PYTHON_MODEL_TEMPLATE = """
# 📋 REF: API_INTEGRATION_GUIDE.md - Database Models
# 🗄️  Modelo SQLAlchemy para {entity}

from sqlalchemy import Column, String, DateTime, Text, Boolean
from sqlalchemy.ext.declarative import declarative_base
from datetime import datetime

Base = declarative_base()

class {ModelName}(Base):
    \"\"\"
    📋 REF: API_INTEGRATION_GUIDE.md - {Module} Models
    Modelo de base de datos para {entity}
    \"\"\"
    __tablename__ = "{table_name}"

    # 📋 REF: API_INTEGRATION_GUIDE.md - ID Fields
    id = Column(String, primary_key=True)     # MongoDB ObjectId
    {entity}_id = Column(String, unique=True)  # Código human-readable
    
    # Campos básicos
    name = Column(String(255), nullable=False)
    description = Column(Text)
    
    # Timestamps
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Estado
    is_active = Column(Boolean, default=True)

    def __repr__(self):
        return f"<{ModelName}(id={{self.id}}, {entity}_id={{self.{entity}_id}}, name={{self.name}})>"
"""

# ============================================================================
# HELPER FUNCTIONS
# ============================================================================

def generate_model_code(entity_name: str, module_name: str) -> dict:
    """
    Genera código de modelo usando las plantillas
    
    Args:
        entity_name: Nombre de la entidad (ej: "employee", "asset")
        module_name: Nombre del módulo (ej: "HR", "IT")
    
    Returns:
        dict: Código generado para frontend y backend
    """
    
    # Convertir nombres
    model_name = entity_name.capitalize()
    entities_name = entity_name + "s"
    entity_id = entity_name + "_id"
    table_name = entities_name.lower()
    
    return {
        "dart_model": DART_MODEL_TEMPLATE.format(
            ModelName=model_name,
            entityId=entity_id.replace("_", ""),
            entity_id=entity_id
        ),
        "dart_screen": DART_SCREEN_TEMPLATE.format(
            ScreenName=f"{model_name}Screen",
            ModelName=model_name,
            ScreenTitle=f"{module_name} - {entities_name.title()}",
            module=entities_name.lower(),
            entityId=entity_id.replace("_", "")
        ),
        "dart_service": DART_SERVICE_TEMPLATE.format(
            ServiceName=f"{model_name}Service",
            ModelName=model_name,
            endpoint=entities_name.lower(),
            module=entities_name.lower()
        ),
        "python_endpoint": PYTHON_ENDPOINT_TEMPLATE.format(
            endpoint=entities_name.lower(),
            entities=entities_name.lower(),
            entity=entity_name.lower(),
            Entity=entity_name.title(),
            ModelName=model_name,
            Module=module_name
        ),
        "python_model": PYTHON_MODEL_TEMPLATE.format(
            ModelName=model_name,
            entity=entity_name.lower(),
            Module=module_name,
            table_name=table_name
        )
    }

# ============================================================================
# USAGE EXAMPLE
# ============================================================================

if __name__ == "__main__":
    # Ejemplo de uso para generar código de un nuevo módulo
    code = generate_model_code("customer", "CRM")
    
    print("=== DART MODEL ===")
    print(code["dart_model"])
    
    print("\n=== PYTHON ENDPOINT ===") 
    print(code["python_endpoint"])
