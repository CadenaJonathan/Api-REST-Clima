# 🔧 Guía de Postman para OpenWeatherMap API

Esta guía te ayudará a probar la API de OpenWeatherMap usando Postman antes de integrarla en la aplicación.

---

## 📥 Configuración Inicial

### 1. Instalar Postman
- Descarga desde: https://www.postman.com/downloads/
- O usa la versión web: https://web.postman.com/

### 2. Obtener API Key
1. Regístrate en: https://openweathermap.org/api
2. Ve a tu perfil → API Keys
3. Copia tu API key

---

## 🧪 Pruebas en Postman

### Prueba 1: Consultar Clima por Ciudad

#### Request Configuration

```
Method: GET
URL: https://api.openweathermap.org/data/2.5/weather
```

#### Query Parameters

| Key | Value | Description |
|-----|-------|-------------|
| `q` | `Querétaro,MX` | Ciudad y código de país |
| `appid` | `TU_API_KEY` | Tu API key |
| `units` | `metric` | Unidades métricas (Celsius) |
| `lang` | `es` | Idioma español |

#### URL Completa de Ejemplo
```
https://api.openweathermap.org/data/2.5/weather?q=Querétaro,MX&appid=TU_API_KEY&units=metric&lang=es
```

#### Respuesta Esperada (200 OK)
```json
{
  "coord": {
    "lon": -100.3899,
    "lat": 20.5888
  },
  "weather": [
    {
      "id": 800,
      "main": "Clear",
      "description": "cielo claro",
      "icon": "01d"
    }
  ],
  "base": "stations",
  "main": {
    "temp": 22.5,
    "feels_like": 21.8,
    "temp_min": 22.5,
    "temp_max": 22.5,
    "pressure": 1013,
    "humidity": 45
  },
  "visibility": 10000,
  "wind": {
    "speed": 3.5,
    "deg": 180
  },
  "clouds": {
    "all": 0
  },
  "dt": 1699876543,
  "sys": {
    "type": 1,
    "id": 1234,
    "country": "MX",
    "sunrise": 1699875123,
    "sunset": 1699916789
  },
  "timezone": -21600,
  "id": 3991328,
  "name": "Querétaro",
  "cod": 200
}
```

---

### Prueba 2: Error - Ciudad No Encontrada

#### Request
```
GET https://api.openweathermap.org/data/2.5/weather?q=CiudadInexistente&appid=TU_API_KEY
```

#### Respuesta Esperada (404 Not Found)
```json
{
  "cod": "404",
  "message": "city not found"
}
```

---

### Prueba 3: Error - API Key Inválida

#### Request
```
GET https://api.openweathermap.org/data/2.5/weather?q=Mexico&appid=invalid_key
```

#### Respuesta Esperada (401 Unauthorized)
```json
{
  "cod": 401,
  "message": "Invalid API key. Please see https://openweathermap.org/faq#error401 for more info."
}
```

---

### Prueba 4: Error - Sin API Key

#### Request
```
GET https://api.openweathermap.org/data/2.5/weather?q=Mexico
```

#### Respuesta Esperada (401 Unauthorized)
```json
{
  "cod": 401,
  "message": "Invalid API key..."
}
```

---

### Prueba 5: Múltiples Ciudades

#### Ciudades de México para Probar

| Ciudad | Query Parameter | País |
|--------|----------------|------|
| Ciudad de México | `q=Mexico City,MX` | MX |
| Guadalajara | `q=Guadalajara,MX` | MX |
| Monterrey | `q=Monterrey,MX` | MX |
| Puebla | `q=Puebla,MX` | MX |
| Cancún | `q=Cancun,MX` | MX |

---

## 📊 Crear Colección en Postman

### Paso 1: Crear Nueva Colección
1. Click en "Collections" en sidebar
2. Click en "+" para nueva colección
3. Nombre: "OpenWeatherMap API - Weather App"

### Paso 2: Agregar Variable de Entorno
1. Click en "Environments"
2. Crear nuevo environment: "Weather App Dev"
3. Agregar variable:
   - Key: `api_key`
   - Value: `TU_API_KEY_AQUI`
   - Type: `secret`

### Paso 3: Agregar Requests a la Colección

#### Request 1: Get Weather - Success
```
Name: Get Weather - Querétaro (Success)
Method: GET
URL: https://api.openweathermap.org/data/2.5/weather
Params:
  - q: Querétaro,MX
  - appid: {{api_key}}
  - units: metric
  - lang: es
```

#### Request 2: Get Weather - Not Found
```
Name: Get Weather - City Not Found (404)
Method: GET
URL: https://api.openweathermap.org/data/2.5/weather
Params:
  - q: CiudadQueNoExiste12345
  - appid: {{api_key}}
```

#### Request 3: Get Weather - Invalid Key
```
Name: Get Weather - Invalid API Key (401)
Method: GET
URL: https://api.openweathermap.org/data/2.5/weather
Params:
  - q: Mexico
  - appid: invalid_api_key_test
```

---

## 🧪 Tests Automatizados en Postman

### Agregar Tests a un Request

En la pestaña "Tests" del request, agregar:

```javascript
// Test 1: Verificar status code
pm.test("Status code is 200", function () {
    pm.response.to.have.status(200);
});

// Test 2: Verificar que hay datos de temperatura
pm.test("Response has temperature data", function () {
    var jsonData = pm.response.json();
    pm.expect(jsonData.main.temp).to.be.a('number');
});

// Test 3: Verificar que la ciudad existe
pm.test("City name is present", function () {
    var jsonData = pm.response.json();
    pm.expect(jsonData.name).to.be.a('string');
    pm.expect(jsonData.name.length).to.be.above(0);
});

// Test 4: Verificar estructura de respuesta
pm.test("Response has required fields", function () {
    var jsonData = pm.response.json();
    pm.expect(jsonData).to.have.property('main');
    pm.expect(jsonData).to.have.property('weather');
    pm.expect(jsonData).to.have.property('wind');
    pm.expect(jsonData).to.have.property('clouds');
});

// Test 5: Verificar que la temperatura está en rango razonable
pm.test("Temperature is in reasonable range", function () {
    var jsonData = pm.response.json();
    var temp = jsonData.main.temp;
    pm.expect(temp).to.be.above(-50); // Mínimo
    pm.expect(temp).to.be.below(60);  // Máximo
});
```

---

## 📝 Documentar Respuestas

### Ejemplo de Documentación en Postman

Para cada request, agregar en la descripción:

```markdown
# Get Weather by City

Consulta el clima actual de una ciudad específica.

## Parameters

- `q` (string, required): Nombre de la ciudad y código de país (ej: "Querétaro,MX")
- `appid` (string, required): API key de OpenWeatherMap
- `units` (string, optional): Sistema de unidades ('metric', 'imperial', 'standard')
- `lang` (string, optional): Idioma de la respuesta ('es', 'en', etc.)

## Success Response (200 OK)

Retorna información completa del clima incluyendo:
- Temperatura actual y sensación térmica
- Humedad y presión
- Velocidad del viento
- Descripción del clima
- Coordenadas geográficas

## Error Responses

- `400 Bad Request`: Parámetros inválidos
- `401 Unauthorized`: API key inválida
- `404 Not Found`: Ciudad no encontrada
- `429 Too Many Requests`: Límite de peticiones excedido
```

---

## 🔄 Ejecutar Colección Completa

### Runner de Postman

1. Click derecho en la colección
2. Seleccionar "Run collection"
3. Configurar:
   - Environment: Weather App Dev
   - Iterations: 1
   - Delay: 1000ms (entre requests)
4. Click "Run Weather App"

### Resultados Esperados
```
✓ Get Weather - Querétaro (Success)
  ✓ Status code is 200
  ✓ Response has temperature data
  ✓ City name is present
  ✓ Response has required fields
  ✓ Temperature is in reasonable range

✗ Get Weather - City Not Found (404)
  ✓ Status code is 404
  ✓ Error message is present

✗ Get Weather - Invalid API Key (401)
  ✓ Status code is 401
  ✓ Unauthorized message present
```

---

## 📤 Exportar Colección

### Para Compartir con el Profesor

1. Click derecho en la colección
2. "Export"
3. Seleccionar "Collection v2.1"
4. Guardar como: `weather-app-postman-collection.json`

### Estructura del Archivo
```json
{
  "info": {
    "name": "OpenWeatherMap API - Weather App",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "item": [
    {
      "name": "Get Weather - Querétaro (Success)",
      "request": {
        "method": "GET",
        "header": [],
        "url": {
          "raw": "https://api.openweathermap.org/data/2.5/weather?q=Querétaro,MX&appid={{api_key}}&units=metric&lang=es",
          "protocol": "https",
          "host": ["api", "openweathermap", "org"],
          "path": ["data", "2.5", "weather"],
          "query": [...]
        }
      }
    }
  ]
}
```

---

## 🎯 Casos de Prueba Adicionales

### Validación de Entrada

| Caso | Input | Resultado Esperado |
|------|-------|-------------------|
| Caracteres especiales | `q=<script>alert</script>` | 404 o error |
| Ciudad con acentos | `q=Cancún,MX` | 200 OK |
| Ciudad con espacios | `q=San Juan del Río,MX` | 200 OK (URL encoded) |
| Input vacío | `q=` | 400 Bad Request |
| Ciudad muy larga | `q=a` x 200 | Depends on API |

### Rate Limiting

Para probar rate limiting (plan gratuito: 60 req/min):

1. Crear loop en Collection Runner
2. Iterations: 100
3. Delay: 0ms
4. Observar cuando aparezca error 429

---

## 📸 Screenshots para Documentación

Captura screenshots de:

1. ✅ Request exitoso con todos los headers
2. ✅ Response JSON formateado
3. ✅ Tests pasando (verde)
4. ✅ Error 404 con mensaje
5. ✅ Error 401 con API key inválida
6. ✅ Collection Runner con resultados
7. ✅ Environment variables configuradas

---

## 🔗 Links Útiles

- **Postman Learning Center**: https://learning.postman.com/
- **OpenWeatherMap API Docs**: https://openweathermap.org/current
- **API Response Codes**: https://openweathermap.org/faq
- **Rate Limits**: https://openweathermap.org/price

---

## ✅ Checklist de Postman

Antes de entregar, verifica que hayas:

- [ ] Creado colección con al menos 3 requests
- [ ] Configurado environment con API key
- [ ] Agregado tests automatizados
- [ ] Probado casos de éxito y error
- [ ] Documentado cada request
- [ ] Ejecutado Collection Runner
- [ ] Exportado colección como JSON
- [ ] Capturado screenshots de resultados

---

**Última actualización**: Noviembre 2025  
**Versión de Postman**: 10.x o superior
