# 💡 Ejemplos de Uso y Código Avanzado

Esta guía muestra ejemplos prácticos de cómo usar y extender la aplicación Weather App.

---

## 🚀 Uso Básico

### Inicializar la App

```dart
// lib/main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Cargar variables de entorno
  await dotenv.load(fileName: ".env");
  
  runApp(const MyApp());
}
```

### Consultar Clima de una Ciudad

```dart
// Crear instancia del servicio
final weatherService = WeatherService();

// Opción 1: Solo ciudad
final weather = await weatherService.getWeather('Querétaro');

// Opción 2: Ciudad con país
final weather = await weatherService.getWeather('Paris', countryCode: 'FR');

// Opción 3: Manejo de errores
try {
  final weather = await weatherService.getWeather('London', countryCode: 'UK');
  print('Temperatura: ${weather.temperature}°C');
} on WeatherException catch (e) {
  print('Error: ${e.message}');
  print('Tipo: ${e.type}');
}
```

---

## 🎨 Personalizar la UI

### Cambiar Colores del Tema

```dart
// lib/main.dart
MaterialApp(
  theme: ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.purple,  // Cambiar color principal
      brightness: Brightness.dark,
    ),
    useMaterial3: true,
  ),
)
```

### Personalizar Tarjeta de Clima

```dart
// lib/screens/weather_screen.dart
Container(
  padding: const EdgeInsets.all(24),
  decoration: BoxDecoration(
    // Cambiar gradiente
    gradient: LinearGradient(
      colors: [Colors.purple[700]!, Colors.pink[400]!],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: BorderRadius.circular(20),
  ),
)
```

---

## 🔧 Extensiones y Mejoras

### 1. Agregar Pronóstico de 5 Días

```dart
// lib/services/weather_service.dart

/// Obtener pronóstico de 5 días
Future<List<ForecastDay>> getForecast(String city) async {
  final apiKey = dotenv.env['OPENWEATHER_API_KEY']!;
  
  final uri = Uri.https(
    'api.openweathermap.org',
    '/data/2.5/forecast',
    {
      'q': city,
      'appid': apiKey,
      'units': 'metric',
      'lang': 'es',
    },
  );
  
  final response = await http.get(uri).timeout(_connectionTimeout);
  
  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final List forecastList = data['list'];
    
    return forecastList
        .map((item) => ForecastDay.fromJson(item))
        .toList();
  }
  
  throw WeatherException('Error obteniendo pronóstico');
}
```

### 2. Búsqueda por Coordenadas GPS

```dart
// Agregar paquete geolocator
// pubspec.yaml
dependencies:
  geolocator: ^10.1.0

// Implementación
Future<WeatherModel> getWeatherByLocation() async {
  // Obtener ubicación actual
  Position position = await Geolocator.getCurrentPosition();
  
  final uri = Uri.https(
    'api.openweathermap.org',
    '/data/2.5/weather',
    {
      'lat': position.latitude.toString(),
      'lon': position.longitude.toString(),
      'appid': dotenv.env['OPENWEATHER_API_KEY']!,
      'units': 'metric',
    },
  );
  
  // ... resto de la implementación
}
```

### 3. Guardar Ciudades Favoritas

```dart
// Agregar paquete shared_preferences
// pubspec.yaml
dependencies:
  shared_preferences: ^2.2.2

// Implementación
class FavoriteCitiesService {
  static const String _key = 'favorite_cities';
  
  Future<void> addFavorite(String city) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();
    
    if (!favorites.contains(city)) {
      favorites.add(city);
      await prefs.setStringList(_key, favorites);
    }
  }
  
  Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? [];
  }
  
  Future<void> removeFavorite(String city) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();
    favorites.remove(city);
    await prefs.setStringList(_key, favorites);
  }
}
```

### 4. Notificaciones de Clima Extremo

```dart
// Agregar paquete flutter_local_notifications
// pubspec.yaml
dependencies:
  flutter_local_notifications: ^16.3.0

// Implementación
class WeatherNotificationService {
  final FlutterLocalNotificationsPlugin _notifications = 
      FlutterLocalNotificationsPlugin();
  
  Future<void> initialize() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iOS = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: iOS);
    
    await _notifications.initialize(settings);
  }
  
  Future<void> notifyExtremeWeather(WeatherModel weather) async {
    // Condiciones extremas
    if (weather.temperature > 35 || weather.temperature < 0) {
      await _notifications.show(
        0,
        '⚠️ Clima Extremo',
        'Temperatura: ${weather.temperature}°C en ${weather.cityName}',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'weather_alerts',
            'Alertas de Clima',
            importance: Importance.high,
          ),
        ),
      );
    }
  }
}
```

---

## 🧪 Testing

### Unit Tests para Validación

```dart
// test/weather_service_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/services/weather_service.dart';

void main() {
  group('WeatherService Validation', () {
    final service = WeatherService();
    
    test('Should accept valid city name', () {
      expect(
        () => service.getWeather('Querétaro'),
        returnsNormally,
      );
    });
    
    test('Should reject empty city name', () {
      expect(
        () => service.getWeather(''),
        throwsA(isA<WeatherException>()),
      );
    });
    
    test('Should reject city name with special characters', () {
      expect(
        () => service.getWeather('<script>alert</script>'),
        throwsA(isA<WeatherException>()),
      );
    });
    
    test('Should reject very long city names', () {
      final longName = 'a' * 200;
      expect(
        () => service.getWeather(longName),
        throwsA(isA<WeatherException>()),
      );
    });
  });
  
  group('WeatherService Sanitization', () {
    test('Should sanitize HTML tags', () {
      final input = '<b>Paris</b>';
      // Implementar test de sanitización
    });
  });
}
```

### Widget Tests para UI

```dart
// test/weather_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/screens/weather_screen.dart';

void main() {
  testWidgets('WeatherScreen shows loading state', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: WeatherScreen()),
    );
    
    // Verificar que aparece el CircularProgressIndicator
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
  
  testWidgets('WeatherScreen shows search bar', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: WeatherScreen()),
    );
    
    // Verificar que hay un TextField para buscar
    expect(find.byType(TextField), findsOneWidget);
  });
  
  testWidgets('Search button triggers search', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: WeatherScreen()),
    );
    
    // Buscar el botón de búsqueda
    final searchButton = find.byIcon(Icons.search);
    expect(searchButton, findsOneWidget);
    
    // Simular tap
    await tester.tap(searchButton);
    await tester.pump();
  });
}
```

---

## 📊 Logging Avanzado

### Implementar Logger Personalizado

```dart
// lib/utils/logger.dart
import 'package:logger/logger.dart';

class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 80,
      colors: true,
      printEmojis: true,
    ),
  );
  
  static void info(String message, [dynamic error]) {
    _logger.i(message, error);
  }
  
  static void warning(String message, [dynamic error]) {
    _logger.w(message, error);
  }
  
  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error, stackTrace);
  }
  
  static void debug(String message, [dynamic error]) {
    _logger.d(message, error);
  }
}

// Uso en weather_service.dart
AppLogger.info('🌍 Consultando clima para: $query');
AppLogger.error('❌ Error al obtener clima', e, stackTrace);
```

---

## 🎯 Analytics y Monitoreo

### Integrar Firebase Analytics

```dart
// pubspec.yaml
dependencies:
  firebase_core: ^2.24.2
  firebase_analytics: ^10.7.4

// lib/main.dart
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp();
  await dotenv.load(fileName: ".env");
  
  runApp(const MyApp());
}

// lib/services/analytics_service.dart
class AnalyticsService {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  
  static Future<void> logWeatherSearch(String city) async {
    await _analytics.logEvent(
      name: 'weather_search',
      parameters: {
        'city': city,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }
  
  static Future<void> logError(String errorType) async {
    await _analytics.logEvent(
      name: 'weather_error',
      parameters: {'error_type': errorType},
    );
  }
}
```

---

## 🌐 Internacionalización (i18n)

### Soporte Multi-idioma

```dart
// pubspec.yaml
dependencies:
  flutter_localizations:
    sdk: flutter
  intl: ^0.18.1

// lib/l10n/app_es.arb (Español)
{
  "appTitle": "Aplicación del Clima",
  "searchHint": "Buscar ciudad...",
  "loading": "Cargando...",
  "error": "Error",
  "retry": "Reintentar"
}

// lib/l10n/app_en.arb (Inglés)
{
  "appTitle": "Weather App",
  "searchHint": "Search city...",
  "loading": "Loading...",
  "error": "Error",
  "retry": "Retry"
}

// Configuración en main.dart
MaterialApp(
  localizationsDelegates: const [
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: const [
    Locale('en', ''),
    Locale('es', ''),
  ],
)
```

---

## 🔐 Seguridad Adicional

### Certificado SSL Pinning

```dart
// pubspec.yaml
dependencies:
  http_certificate_pinning: ^2.0.0

// Implementación
import 'package:http_certificate_pinning/http_certificate_pinning.dart';

class SecureHttpClient {
  static Future<http.Response> get(Uri uri) async {
    List<String> fingerprints = [
      'SHA-256 FINGERPRINT DEL CERTIFICADO',
    ];
    
    return await HttpCertificatePinning.get(
      uri.toString(),
      sha: SHA.SHA256,
      fingerprints: fingerprints,
    );
  }
}
```

### Ofuscación de Código

```bash
# Compilar con ofuscación
flutter build apk --obfuscate --split-debug-info=./debug-info
flutter build appbundle --obfuscate --split-debug-info=./debug-info
```

---

## 📱 Responsive Design

### Adaptar UI a Diferentes Tamaños

```dart
// lib/utils/screen_utils.dart
class ScreenUtils {
  static bool isTablet(BuildContext context) {
    return MediaQuery.of(context).size.shortestSide >= 600;
  }
  
  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }
}

// Uso en weather_screen.dart
Widget build(BuildContext context) {
  final isTablet = ScreenUtils.isTablet(context);
  
  return GridView.count(
    crossAxisCount: isTablet ? 4 : 2,  // Más columnas en tablets
    // ...
  );
}
```

---

## 🎨 Animaciones

### Animar Transiciones

```dart
// Animación de temperatura
AnimatedSwitcher(
  duration: const Duration(milliseconds: 500),
  child: Text(
    '${weather.temperature.round()}°C',
    key: ValueKey(weather.temperature),
    style: const TextStyle(fontSize: 64),
  ),
)

// Animación de carga
AnimatedOpacity(
  opacity: _isLoading ? 1.0 : 0.0,
  duration: const Duration(milliseconds: 300),
  child: const CircularProgressIndicator(),
)
```

---

## 🚀 Performance

### Optimizar Imágenes

```dart
// Usar cached_network_image para íconos
// pubspec.yaml
dependencies:
  cached_network_image: ^3.3.1

// Implementación
CachedNetworkImage(
  imageUrl: weather.getIconUrl(),
  placeholder: (context, url) => const CircularProgressIndicator(),
  errorWidget: (context, url, error) => const Icon(Icons.error),
)
```

### Lazy Loading

```dart
// Para lista de ciudades favoritas
ListView.builder(
  itemCount: cities.length,
  itemBuilder: (context, index) {
    return FutureBuilder<WeatherModel>(
      future: _weatherService.getWeather(cities[index]),
      builder: (context, snapshot) {
        // Renderizar solo cuando sea visible
      },
    );
  },
)
```

---

## 📦 Build y Release

### Preparar para Producción

```bash
# Android
flutter build appbundle --release

# iOS
flutter build ipa --release

# Verificar tamaño
flutter build apk --analyze-size
```

### Configurar ProGuard (Android)

```properties
# android/app/proguard-rules.pro
-keep class io.flutter.** { *; }
-keep class com.google.** { *; }
-dontwarn io.flutter.**
```

---

## ✅ Checklist de Mejoras

Considera implementar:

- [ ] Tests unitarios completos
- [ ] Tests de integración
- [ ] CI/CD pipeline
- [ ] Monitoreo con Firebase
- [ ] Crash reporting
- [ ] A/B testing
- [ ] Dark/Light mode toggle
- [ ] Notificaciones push
- [ ] Widget de home screen
- [ ] Soporte offline mejorado

---

**Documentación actualizada**: Noviembre 2025  
**Para más ejemplos**: Revisa la documentación oficial de Flutter
