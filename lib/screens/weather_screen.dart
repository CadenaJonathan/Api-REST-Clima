import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final WeatherService _weatherService = WeatherService();
  final TextEditingController _cityController = TextEditingController();
  
  // Estados de la UI
  bool _isLoading = false;
  WeatherModel? _weatherData;
  String? _errorMessage;
  
  @override
  void initState() {
    super.initState();
    // Cargar clima de Querétaro por defecto
    _fetchWeather('Querétaro', countryCode: 'MX');
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  /// Obtener datos del clima
  Future<void> _fetchWeather(String city, {String? countryCode}) async {
    if (city.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Por favor ingresa el nombre de una ciudad';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _weatherData = null;
    });

    try {
      final weather = await _weatherService.getWeather(
        city,
        countryCode: countryCode,
      );
      
      setState(() {
        _weatherData = weather;
        _isLoading = false;
      });
    } on WeatherException catch (e) {
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error inesperado: $e';
        _isLoading = false;
      });
    }
  }

  /// Reintentar última búsqueda
  void _retry() {
    final city = _cityController.text.isNotEmpty 
        ? _cityController.text 
        : 'Querétaro';
    _fetchWeather(city, countryCode: 'MX');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: const Text(
          '☀️ Weather App',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF2D2D2D),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _retry,
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: Column(
        children: [
          // Barra de búsqueda
          _buildSearchBar(),
          
          // Contenido principal
          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
    );
  }

  /// Barra de búsqueda
  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: const Color(0xFF2D2D2D),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _cityController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Buscar ciudad...',
                hintStyle: TextStyle(color: Colors.grey[400]),
                filled: true,
                fillColor: const Color(0xFF3D3D3D),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onSubmitted: (value) => _fetchWeather(value, countryCode: 'MX'),
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: () => _fetchWeather(
              _cityController.text,
              countryCode: 'MX',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              padding: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Icon(Icons.search, color: Colors.white),
          ),
        ],
      ),
    );
  }

  /// Construir contenido según el estado
  Widget _buildContent() {
    // Estado: CARGANDO
    if (_isLoading) {
      return _buildLoadingState();
    }
    
    // Estado: ERROR
    if (_errorMessage != null) {
      return _buildErrorState();
    }
    
    // Estado: VACÍO (primera carga)
    if (_weatherData == null) {
      return _buildEmptyState();
    }
    
    // Estado: ÉXITO (con datos)
    return _buildSuccessState();
  }

  /// Estado de carga
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
          ),
          const SizedBox(height: 20),
          Text(
            'Obteniendo datos del clima...',
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  /// Estado de error
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: Colors.red[400],
            ),
            const SizedBox(height: 20),
            Text(
              'Error',
              style: TextStyle(
                color: Colors.red[400],
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _retry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Estado vacío
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.cloud_outlined,
            size: 80,
            color: Colors.grey[600],
          ),
          const SizedBox(height: 20),
          Text(
            'No hay datos disponibles',
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Busca una ciudad para ver el clima',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  /// Estado de éxito con datos
  Widget _buildSuccessState() {
    final weather = _weatherData!;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Tarjeta principal de clima
          _buildMainWeatherCard(weather),
          
          const SizedBox(height: 20),
          
          // Detalles adicionales
          _buildDetailsGrid(weather),
          
          const SizedBox(height: 20),
          
          // Información de caché
          _buildCacheInfo(),
        ],
      ),
    );
  }

  /// Tarjeta principal con temperatura
  Widget _buildMainWeatherCard(WeatherModel weather) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[700]!, Colors.blue[400]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Ciudad y país
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on, color: Colors.white, size: 24),
              const SizedBox(width: 8),
              Text(
                '${weather.cityName}, ${weather.country}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Ícono del clima
          Image.network(
            weather.getIconUrl(),
            width: 120,
            height: 120,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.wb_sunny,
                size: 120,
                color: Colors.white,
              );
            },
          ),
          
          const SizedBox(height: 10),
          
          // Temperatura
          Text(
            '${weather.temperature.round()}°C',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 64,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          // Descripción
          Text(
            weather.description.toUpperCase(),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 18,
              letterSpacing: 1.5,
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Sensación térmica
          Text(
            'Sensación térmica: ${weather.feelsLike.round()}°C',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  /// Grid con detalles del clima
  Widget _buildDetailsGrid(WeatherModel weather) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildDetailCard(
          icon: Icons.water_drop,
          label: 'Humedad',
          value: '${weather.humidity}%',
          color: Colors.cyan,
        ),
        _buildDetailCard(
          icon: Icons.air,
          label: 'Viento',
          value: '${weather.windSpeed} m/s',
          color: Colors.teal,
        ),
        _buildDetailCard(
          icon: Icons.compress,
          label: 'Presión',
          value: '${weather.pressure} hPa',
          color: Colors.orange,
        ),
        _buildDetailCard(
          icon: Icons.thermostat,
          label: 'Sensación',
          value: '${weather.feelsLike.round()}°C',
          color: Colors.red,
        ),
      ],
    );
  }

  /// Tarjeta de detalle individual
  Widget _buildDetailCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  /// Información sobre el caché
  Widget _buildCacheInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.grey[400], size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Los datos se cachean por 10 minutos para reducir peticiones',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
