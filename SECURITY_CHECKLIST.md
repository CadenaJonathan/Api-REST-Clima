# Checklist de Seguridad OWASP - Weather App

## 📋 REST Security Cheat Sheet

Basado en: https://cheatsheetseries.owasp.org/cheatsheets/REST_Security_Cheat_Sheet.html

###  1. Seguridad de Comunicación

- [x] **HTTPS Obligatorio**: Todas las peticiones usan `Uri.https()`
- [x] **TLS 1.2+**: Manejado por el cliente HTTP de Flutter
- [x] **Validación de certificados**: Habilitado por defecto

**Implementación**:
```dart
final uri = Uri.https(
  'api.openweathermap.org',  // Solo HTTPS
  '/data/2.5/weather',
  {...},
);
```

---

###  2. Autenticación y Autorización

- [x] **API Key segura**: Almacenada en `.env`, no en código
- [x] **No hardcoded secrets**: Uso de `flutter_dotenv`
- [x] **Validación de API key**: Verificación antes de usar

**Implementación**:
```dart
// .env (no commiteado)
OPENWEATHER_API_KEY=tu_key_secreta

// Lectura segura
final apiKey = dotenv.env['OPENWEATHER_API_KEY'];
if (apiKey == null || apiKey.isEmpty) {
  throw WeatherException('API Key no configurada');
}
```

---

###  3. Validación de Entrada (Input Validation)

- [x] **Whitelist validation**: Solo caracteres permitidos
- [x] **Longitud máxima**: Límite de 100 caracteres
- [x] **Sanitización**: Remoción de caracteres peligrosos
- [x] **Validación de formato**: RegExp para validar patrón

**Implementación**:
```dart
String _validateAndSanitizeCity(String city) {
  final trimmed = city.trim();
  
  // Longitud
  if (trimmed.length > 100) {
    throw WeatherException('Nombre demasiado largo');
  }
  
  // Whitelist: solo letras, espacios, guiones, comas
  final sanitized = trimmed.replaceAll(
    RegExp(r'[^a-zA-ZáéíóúñÑ\s,\-]'), 
    ''
  );
  
  return sanitized;
}
```

---

### 4. Sanitización de Salida (Output Encoding)

- [x] **Prevención XSS**: Remoción de tags HTML
- [x] **Escape de caracteres especiales**: Limpieza de `<>"'`
- [x] **Validación de tipo**: Conversiones seguras a int/double

**Implementación**:
```dart
static String _sanitizeText(String text) {
  return text
      .replaceAll(RegExp(r'<[^>]*>'), '')    // HTML tags
      .replaceAll(RegExp(r'[<>\"\'`]'), '') // Caracteres peligrosos
      .trim();
}
```

---

###  5. Rate Limiting y DoS Prevention

- [x] **Timeout configurado**: 10 segundos para conexión/recepción
- [x] **Límite de longitud**: Previene inputs excesivos
- [x] **Cache defensiva**: Reduce peticiones repetidas
- [x] **Manejo de 429**: Detección de rate limiting

**Implementación**:
```dart
// Timeouts
static const Duration _connectionTimeout = Duration(seconds: 10);
await http.get(uri).timeout(_connectionTimeout);

// Cache 10 minutos
static const Duration _cacheDuration = Duration(minutes: 10);

// Límite de cache (prevenir memory leaks)
if (_cache.length > 50) {
  // Remover entrada más antigua
}
```

---

###  6. Error Handling

- [x] **No información sensible en errores**: Mensajes genéricos al usuario
- [x] **Logging seguro**: No se loggean API keys ni datos sensibles
- [x] **Códigos HTTP específicos**: Manejo diferenciado
- [x] **Graceful degradation**: Estados de error claros en UI

**Implementación**:
```dart
switch (response.statusCode) {
  case 401:
    throw WeatherException('API Key inválida');
  case 404:
    throw WeatherException('Ciudad no encontrada');
  case 429:
    throw WeatherException('Límite de peticiones excedido');
  case 500:
    throw WeatherException('Error en el servidor');
  // ...
}
```

---

###  7. Gestión de Secretos

- [x] **.env no commiteado**: Incluido en `.gitignore`
- [x] **.env.example proporcionado**: Template para otros desarrolladores
- [x] **Validación en runtime**: Verifica presencia de API key
- [x] **No secrets en código**: Zero hardcoded credentials

**Implementación**:
```bash
# .gitignore
.env
*.env
!.env.example
```

---

### 8. Resilience (Resiliencia)

- [x] **Retry exponencial**: 3 intentos con backoff
- [x] **Circuit breaker básico**: No reintentar en ciertos errores
- [x] **Timeout handling**: Manejo de conexiones lentas
- [x] **Fallback a cache**: Datos cacheados como respaldo

**Implementación**:
```dart
Future<WeatherModel> _executeWithRetry(operation) async {
  int attempt = 0;
  Duration delay = Duration(seconds: 1);
  
  while (attempt < _maxRetries) {
    try {
      return await operation();
    } catch (e) {
      if (!_shouldRetry(e.type)) rethrow;
      
      attempt++;
      await Future.delayed(delay);
      delay *= 2; // Exponential backoff
    }
  }
}
```

---

###  9. Data Protection

- [x] **Datos en tránsito**: Cifrados con HTTPS/TLS
- [x] **Mínimos datos solicitados**: Solo lo necesario
- [x] **No almacenamiento persistente sensible**: Cache en memoria
- [x] **Validación de tipos**: Conversiones seguras

---

###  10. Logging y Monitoring

- [x] **Logs de seguridad**: Errores de validación registrados
- [x] **No log de secretos**: API keys no se imprimen
- [x] **Información de debug útil**: Estados de petición visibles
- [x] **Diferenciación dev/prod**: Print statements solo en desarrollo

**Implementación**:
```dart
print(' Consultando clima para: $query');  // OK
print(' Respuesta recibida - Status: ${response.statusCode}');  // OK
// NUNCA: print('API Key: $apiKey');  ❌
```

---

## Controles Adicionales Implementados

### OWASP Top 10 Mobile

1. **M1: Improper Platform Usage** 
   - Uso correcto de permisos (solo internet)
   - No almacenamiento inseguro

2. **M2: Insecure Data Storage** 
   - No datos sensibles en SharedPreferences
   - Cache solo en memoria

3. **M3: Insecure Communication** 
   - HTTPS obligatorio
   - Validación de certificados

4. **M4: Insecure Authentication** 
   - API key desde variables de entorno
   - No credenciales hardcoded

5. **M5: Insufficient Cryptography** 
   - TLS 1.2+ para transporte
   - No criptografía custom (uso de estándares)


**Documento generado**: Noviembre 2025  
**Basado en**: OWASP REST Security Cheat Sheet, OWASP Mobile Top 10  
**Autor**: Jonathan - UTSJR
