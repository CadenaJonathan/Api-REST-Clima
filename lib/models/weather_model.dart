/// Modelo de datos para la respuesta de OpenWeatherMap API
class WeatherModel {
  final String cityName;
  final String country;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final String description;
  final String icon;
  final double windSpeed;
  final int pressure;

  WeatherModel({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.description,
    required this.icon,
    required this.windSpeed,
    required this.pressure,
  });

  /// Factory constructor para crear instancia desde JSON
  /// Implementa validación y sanitización de datos
  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    try {
      // Validación de campos requeridos
      if (!json.containsKey('name') ||
          !json.containsKey('main') ||
          !json.containsKey('weather')) {
        throw FormatException('Datos incompletos en la respuesta API');
      }

      final main = json['main'] as Map<String, dynamic>;
      final weather = (json['weather'] as List).first as Map<String, dynamic>;
      final wind = json['wind'] as Map<String, dynamic>? ?? {};
      final sys = json['sys'] as Map<String, dynamic>? ?? {};

      return WeatherModel(
        // Sanitización de texto - eliminar caracteres peligrosos
        cityName: _sanitizeText(json['name']?.toString() ?? 'Unknown'),
        country: _sanitizeText(sys['country']?.toString() ?? ''),
        temperature: _toDouble(main['temp']),
        feelsLike: _toDouble(main['feels_like']),
        humidity: _toInt(main['humidity']),
        description: _sanitizeText(weather['description']?.toString() ?? ''),
        icon: _sanitizeText(weather['icon']?.toString() ?? '01d'),
        windSpeed: _toDouble(wind['speed']),
        pressure: _toInt(main['pressure']),
      );
    } catch (e) {
      throw FormatException('Error al parsear datos del clima: $e');
    }
  }

  /// Sanitiza texto para prevenir inyecciones
  static String _sanitizeText(String text) {
    // Remover caracteres HTML y scripts potencialmente peligrosos
    return text
        .replaceAll(RegExp(r'<[^>]*>'), '') // Remover tags HTML
        .replaceAll(
            RegExp(r'''[<>"';`]'''), '') // Remover caracteres peligrosos
        .trim();
  }

  /// Conversión segura a double
  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  /// Conversión segura a int
  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  /// Obtener URL del ícono del clima
  String getIconUrl() {
    return 'https://openweathermap.org/img/wn/$icon@2x.png';
  }
}
