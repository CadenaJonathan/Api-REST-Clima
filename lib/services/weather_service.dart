import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/weather_model.dart';

/// Servicio para interactuar con OpenWeatherMap API
/// Implementa mejores prácticas de OWASP para APIs REST
class WeatherService {
  static const String _baseUrl = 'api.openweathermap.org';
  static const String _weatherPath = '/data/2.5/weather';
  
  // Configuración de timeouts según OWASP
  static const Duration _connectionTimeout = Duration(seconds: 10);
  static const Duration _receiveTimeout = Duration(seconds: 10);
  
  // Configuración de retry exponencial
  static const int _maxRetries = 3;
  static const Duration _initialRetryDelay = Duration(seconds: 1);
  
  // Cache defensiva simple (en producción usar paquete como cached_network_image)
  static final Map<String, _CacheEntry> _cache = {};
  static const Duration _cacheDuration = Duration(minutes: 10);

  /// Obtener el clima para una ciudad específica
  /// 
  /// [city]: Nombre de la ciudad (se validará y sanitizará)
  /// [countryCode]: Código de país opcional (ej: 'MX', 'US')
  /// 
  /// Throws [WeatherException] en caso de error
  Future<WeatherModel> getWeather(String city, {String? countryCode}) async {
    // 1. VALIDACIÓN DE ENTRADA (OWASP Input Validation)
    final validatedCity = _validateAndSanitizeCity(city);
    
    // Construir query con país si se proporciona
    final query = countryCode != null 
        ? '$validatedCity,$countryCode' 
        : validatedCity;
    
    // 2. VERIFICAR CACHE
    final cacheKey = query.toLowerCase();
    final cachedData = _getFromCache(cacheKey);
    if (cachedData != null) {
      print('Datos obtenidos de caché para: $query');
      return cachedData;
    }
    
    // 3. OBTENER API KEY DE FORMA SEGURA
    final apiKey = dotenv.env['OPENWEATHER_API_KEY'];
    if (apiKey == null || apiKey.isEmpty || apiKey == 'your_api_key_here') {
      throw WeatherException(
        'API Key no configurada. Por favor configura OPENWEATHER_API_KEY en el archivo .env',
        type: WeatherErrorType.configuration,
      );
    }
    
    // 4. CONSTRUIR URI SEGURO (HTTPS obligatorio)
    final uri = Uri.https(
      _baseUrl,
      _weatherPath,
      {
        'q': query,
        'appid': apiKey,
        'units': 'metric', // Celsius
        'lang': 'es', // Descripciones en español
      },
    );
    
    print('Consultando clima para: $query');
    
    // 5. REALIZAR PETICIÓN CON RETRY EXPONENCIAL
    return await _executeWithRetry(() => _makeRequest(uri, cacheKey));
  }

  /// Validar y sanitizar el nombre de la ciudad
  String _validateAndSanitizeCity(String city) {
    // Remover espacios al inicio y final
    final trimmed = city.trim();
    
    // Validar que no esté vacío
    if (trimmed.isEmpty) {
      throw WeatherException(
        'El nombre de la ciudad no puede estar vacío',
        type: WeatherErrorType.validation,
      );
    }
    
    // Validar longitud (prevenir DoS)
    if (trimmed.length > 100) {
      throw WeatherException(
        'El nombre de la ciudad es demasiado largo',
        type: WeatherErrorType.validation,
      );
    }
    
    // Sanitizar: solo permitir letras, espacios, guiones y comas
    // Prevenir inyecciones SQL/NoSQL, XSS, etc.
    final sanitized = trimmed.replaceAll(RegExp(r'[^a-zA-ZáéíóúñÑ\s,\-]'), '');
    
    if (sanitized.isEmpty) {
      throw WeatherException(
        'El nombre de la ciudad contiene caracteres no válidos',
        type: WeatherErrorType.validation,
      );
    }
    
    return sanitized;
  }

  /// Realizar petición HTTP con timeouts
  Future<WeatherModel> _makeRequest(Uri uri, String cacheKey) async {
    try {
      // Cliente HTTP con timeout
      final response = await http
          .get(uri)
          .timeout(_connectionTimeout);
      
      print('Respuesta recibida - Status: ${response.statusCode}');
      
      // Manejo de códigos de estado HTTP
      switch (response.statusCode) {
        case 200:
          // Éxito - parsear y cachear respuesta
          final data = json.decode(response.body);
          final weather = WeatherModel.fromJson(data);
          _saveToCache(cacheKey, weather);
          return weather;
          
        case 401:
          throw WeatherException(
            'API Key inválida. Verifica tu configuración en .env',
            type: WeatherErrorType.authentication,
          );
          
        case 404:
          throw WeatherException(
            'Ciudad no encontrada. Verifica el nombre e intenta de nuevo',
            type: WeatherErrorType.notFound,
          );
          
        case 429:
          throw WeatherException(
            'Límite de peticiones excedido. Intenta más tarde',
            type: WeatherErrorType.rateLimited,
          );
          
        case 500:
        case 502:
        case 503:
          throw WeatherException(
            'Error en el servidor. Intenta más tarde',
            type: WeatherErrorType.serverError,
          );
          
        default:
          throw WeatherException(
            'Error inesperado (${response.statusCode}): ${response.body}',
            type: WeatherErrorType.unknown,
          );
      }
    } on TimeoutException {
      throw WeatherException(
        'Tiempo de espera agotado. Verifica tu conexión a internet',
        type: WeatherErrorType.timeout,
      );
    } on FormatException catch (e) {
      throw WeatherException(
        'Error al procesar la respuesta del servidor: $e',
        type: WeatherErrorType.parsing,
      );
    } on http.ClientException catch (e) {
      throw WeatherException(
        'Error de red: ${e.message}',
        type: WeatherErrorType.network,
      );
    }
  }

  /// Ejecutar petición con retry exponencial
  Future<WeatherModel> _executeWithRetry(
    Future<WeatherModel> Function() operation,
  ) async {
    int attempt = 0;
    Duration delay = _initialRetryDelay;
    
    while (attempt < _maxRetries) {
      try {
        return await operation();
      } on WeatherException catch (e) {
        // No reintentar en ciertos errores
        if (!_shouldRetry(e.type)) {
          rethrow;
        }
        
        attempt++;
        if (attempt >= _maxRetries) {
          rethrow;
        }
        
        print(' Intento $attempt falló, reintentando en ${delay.inSeconds}s...');
        await Future.delayed(delay);
        
        // Exponential backoff: duplicar el delay en cada intento
        delay *= 2;
      }
    }
    
    throw WeatherException(
      'No se pudo obtener el clima después de $_maxRetries intentos',
      type: WeatherErrorType.unknown,
    );
  }

  /// Determinar si un error debe reintentarse
  bool _shouldRetry(WeatherErrorType type) {
    return type == WeatherErrorType.timeout ||
           type == WeatherErrorType.network ||
           type == WeatherErrorType.serverError;
  }

  // --- CACHE DEFENSIVA ---
  
  WeatherModel? _getFromCache(String key) {
    final entry = _cache[key];
    if (entry == null) return null;
    
    // Verificar si el cache expiró
    if (DateTime.now().difference(entry.timestamp) > _cacheDuration) {
      _cache.remove(key);
      return null;
    }
    
    return entry.data;
  }

  void _saveToCache(String key, WeatherModel data) {
    _cache[key] = _CacheEntry(data: data, timestamp: DateTime.now());
    
    // Limitar tamaño del cache (prevenir memory leaks)
    if (_cache.length > 50) {
      // Remover entrada más antigua
      final oldestKey = _cache.entries
          .reduce((a, b) => a.value.timestamp.isBefore(b.value.timestamp) ? a : b)
          .key;
      _cache.remove(oldestKey);
    }
  }

  /// Limpiar cache manualmente
  void clearCache() {
    _cache.clear();
    print('🧹 Cache limpiado');
  }
}

/// Entrada de cache con timestamp
class _CacheEntry {
  final WeatherModel data;
  final DateTime timestamp;

  _CacheEntry({required this.data, required this.timestamp});
}

/// Excepción personalizada para errores del servicio
class WeatherException implements Exception {
  final String message;
  final WeatherErrorType type;

  WeatherException(this.message, {required this.type});

  @override
  String toString() => message;
}

/// Tipos de errores posibles
enum WeatherErrorType {
  validation,
  configuration,
  authentication,
  notFound,
  rateLimited,
  timeout,
  network,
  serverError,
  parsing,
  unknown,
}
