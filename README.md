# 🌤️ Weather App - Integración Segura de API REST

Aplicación Flutter que consume la API de OpenWeatherMap siguiendo las mejores prácticas de seguridad de OWASP.

## 📋 Características Implementadas

### ✅ Requisitos Cumplidos

1. **Consumo de API REST (OpenWeatherMap)**
   - Peticiones HTTPS obligatorias
   - Parseo seguro de JSON
   - Manejo robusto de errores

2. **Estados de UI Completos**
   - ⏳ Estado de carga (Loading)
   - ✅ Estado de éxito (Success)
   - ❌ Estado de error (Error)
   - 📭 Estado vacío (Empty)

3. **Seguridad (OWASP)**
   - Validación de entrada (ciudad)
   - Sanitización de texto mostrado
   - Manejo seguro de API keys con `.env`
   - Timeouts configurados
   - Rate limiting awareness

4. **Características Avanzadas**
   - Retry exponencial (3 intentos)
   - Cache defensiva (10 minutos)
   - Manejo específico de códigos HTTP (401, 404, 429, 500, etc.)

## 🚀 Instalación

### Prerrequisitos

- Flutter SDK (>=3.0.0)
- Dart SDK
- Editor (VS Code, Android Studio, etc.)
- Emulador o dispositivo físico

### Paso 1: Clonar o descargar el proyecto

```bash
# Si usas Git
git clone <tu-repositorio>
cd weather_app

# O simplemente descarga y descomprime el proyecto
```

### Paso 2: Obtener API Key de OpenWeatherMap

1. Ve a [OpenWeatherMap](https://openweathermap.org/api)
2. Crea una cuenta gratuita
3. Ve a "API keys" en tu perfil
4. Copia tu API key

### Paso 3: Configurar variables de entorno

```bash
# Copiar el archivo de ejemplo
cp .env.example .env

# Editar .env y agregar tu API key
# .env
OPENWEATHER_API_KEY=tu_api_key_aqui
```

⚠️ **IMPORTANTE**: Nunca subas el archivo `.env` a Git. Ya está incluido en `.gitignore`.

### Paso 4: Instalar dependencias

```bash
flutter pub get
```

### Paso 5: Ejecutar la aplicación

```bash
# En emulador
flutter run

# En dispositivo físico conectado
flutter run -d <device_id>

# Listar dispositivos disponibles
flutter devices
```

## 📦 Dependencias Utilizadas

```yaml
dependencies:
  http: ^1.1.0              # Cliente HTTP para peticiones REST
  flutter_dotenv: ^5.1.0    # Manejo seguro de variables de entorno
```

## 🏗️ Arquitectura del Proyecto

```
weather_app/
├── lib/
│   ├── main.dart                    # Punto de entrada
│   ├── models/
│   │   └── weather_model.dart       # Modelo de datos con validación
│   ├── services/
│   │   └── weather_service.dart     # Servicio API con seguridad
│   └── screens/
│       └── weather_screen.dart      # UI con manejo de estados
├── .env.example                     # Plantilla de variables de entorno
├── .gitignore                       # Excluye .env y archivos sensibles
├── pubspec.yaml                     # Dependencias del proyecto
└── README.md                        # Este archivo
```

## 🔒 Medidas de Seguridad Implementadas

### 1. Validación de Entrada (OWASP Input Validation)

```dart
// Validación en weather_service.dart
String _validateAndSanitizeCity(String city) {
  final trimmed = city.trim();
  
  // Validar que no esté vacío
  if (trimmed.isEmpty) throw WeatherException(...);
  
  // Validar longitud (prevenir DoS)
  if (trimmed.length > 100) throw WeatherException(...);
  
  // Sanitizar: solo letras, espacios, guiones y comas
  final sanitized = trimmed.replaceAll(RegExp(r'[^a-zA-ZáéíóúñÑ\s,\-]'), '');
  
  return sanitized;
}
```

### 2. Sanitización de Salida (XSS Prevention)

```dart
// Sanitización en weather_model.dart
static String _sanitizeText(String text) {
  return text
      .replaceAll(RegExp(r'<[^>]*>'), '')  // Remover tags HTML
      .replaceAll(RegExp(r'[<>\"\'`]'), '') // Remover caracteres peligrosos
      .trim();
}
```

### 3. Manejo Seguro de Secretos

- ✅ API key almacenada en `.env`
- ✅ `.env` excluido de Git
- ✅ `.env.example` como plantilla
- ✅ Validación de API key en runtime

### 4. HTTPS Obligatorio

```dart
// Solo se permite HTTPS
final uri = Uri.https(
  'api.openweathermap.org',
  '/data/2.5/weather',
  {...},
);
```

### 5. Timeouts Configurados

```dart
static const Duration _connectionTimeout = Duration(seconds: 10);
static const Duration _receiveTimeout = Duration(seconds: 10);

final response = await http.get(uri).timeout(_connectionTimeout);
```

### 6. Retry Exponencial

```dart
// Reintentos con backoff exponencial
int maxRetries = 3;
Duration delay = Duration(seconds: 1);

// En cada intento fallido:
delay *= 2; // 1s -> 2s -> 4s
```

### 7. Cache Defensiva

```dart
// Cache de 10 minutos para reducir peticiones
static const Duration _cacheDuration = Duration(minutes: 10);

// Límite de 50 entradas para prevenir memory leaks
if (_cache.length > 50) {
  // Remover entrada más antigua
}
```

## 🧪 Pruebas

### Pruebas en Emulador

```bash
# Iniciar emulador Android
flutter emulators --launch <emulator_id>

# Ejecutar app
flutter run
```

### Pruebas en Dispositivo Físico

1. Habilitar "Opciones de desarrollador" en el dispositivo
2. Activar "Depuración USB"
3. Conectar dispositivo por USB
4. Ejecutar:

```bash
flutter devices
flutter run -d <device_id>
```

### Casos de Prueba

- [x] Ciudad válida (ej: "Querétaro")
- [x] Ciudad inexistente (ej: "asdfghjkl")
- [x] Entrada vacía
- [x] Caracteres especiales
- [x] Sin conexión a internet
- [x] API key inválida
- [x] Rate limiting (demasiadas peticiones)
- [x] Timeout de red
- [x] Cache funcionando

## 📱 Capturas de Pantalla

### Estado de Éxito
![Success State](screenshots/success.png)

### Estado de Carga
![Loading State](screenshots/loading.png)

### Estado de Error
![Error State](screenshots/error.png)

## 🐛 Manejo de Errores

La aplicación maneja los siguientes códigos de error HTTP:

| Código | Descripción | Acción |
|--------|-------------|--------|
| 200 | Éxito | Mostrar datos |
| 401 | API key inválida | Error de autenticación |
| 404 | Ciudad no encontrada | Error de validación |
| 429 | Rate limit excedido | Error temporal |
| 500-503 | Error del servidor | Reintentar |
| Timeout | Sin respuesta | Reintentar |

## 📚 Referencias

- [OpenWeatherMap API Docs](https://openweathermap.org/api)
- [Flutter HTTP Package](https://pub.dev/packages/http)
- [Flutter Dotenv](https://pub.dev/packages/flutter_dotenv)
- [OWASP REST Security](https://cheatsheetseries.owasp.org/cheatsheets/REST_Security_Cheat_Sheet.html)
- [Flutter Network Requests](https://docs.flutter.dev/cookbook/networking/fetch-data)

## 👨‍💻 Autor

**Jonathan**  
Universidad Tecnológica de San Juan del Río  
Ingeniería en Desarrollo y Gestión de Software

## 📄 Licencia

Este proyecto fue creado con fines educativos para la materia de Desarrollo Móvil.

---

## 🔍 Verificación de Seguridad

### Checklist OWASP

- [x] Validación de entrada
- [x] Sanitización de salida
- [x] HTTPS obligatorio
- [x] Manejo seguro de secretos
- [x] Timeouts configurados
- [x] Rate limiting awareness
- [x] Manejo de errores robusto
- [x] Cache defensiva
- [x] Prevención de DoS
- [x] No logs de datos sensibles

## 🚨 Solución de Problemas

### Error: "API Key no configurada"

**Solución**: Verifica que el archivo `.env` existe y contiene:
```
OPENWEATHER_API_KEY=tu_api_key_aqui
```

### Error: "Ciudad no encontrada"

**Solución**: Verifica la ortografía de la ciudad. Puedes agregar el código de país:
```dart
_fetchWeather('Paris', countryCode: 'FR');
```

### Error: "Límite de peticiones excedido"

**Solución**: La API gratuita tiene límite de 60 peticiones/minuto. Espera un momento o usa el cache.

### Error de compilación

**Solución**:
```bash
flutter clean
flutter pub get
flutter run
```

## 🎯 Próximas Mejoras

- [ ] Búsqueda por coordenadas GPS
- [ ] Pronóstico de 5 días
- [ ] Modo claro/oscuro
- [ ] Múltiples ciudades favoritas
- [ ] Gráficas de temperatura
- [ ] Notificaciones de clima extremo
- [ ] Internacionalización (i18n)

## 📞 Soporte

Si encuentras algún problema o tienes preguntas:

1. Revisa la sección de "Solución de Problemas"
2. Verifica los logs en la consola
3. Contacta al profesor o compañeros de clase

---

**Fecha de creación**: Noviembre 2025  
**Versión**: 1.0.0
