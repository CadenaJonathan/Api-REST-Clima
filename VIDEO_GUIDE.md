# 🎥 Guía para Grabar Video de Evidencia

## 📋 Checklist de contenido

El video debe mostrar los siguientes puntos (duración recomendada: 2-3 minutos):

### 1. Introducción (10 segundos)
- [ ] Mostrar título: "Weather App - Integración Segura API REST"
- [ ] Mencionar tu nombre y universidad

### 2. Código Fuente (30 segundos)
- [ ] Abrir VS Code o Android Studio
- [ ] Mostrar estructura del proyecto
- [ ] Abrir `lib/services/weather_service.dart`
- [ ] Resaltar validación de entrada (línea ~150)
- [ ] Mostrar sanitización (línea ~180)
- [ ] Abrir `.env.example` y explicar manejo de secretos

### 3. Archivo .env (15 segundos)
- [ ] Mostrar archivo `.env` (¡SIN mostrar tu API key real!)
- [ ] Explicar que está en `.gitignore`
- [ ] Mostrar que `.env` NO aparece en Git

### 4. Ejecución en Emulador (60 segundos)
- [ ] Ejecutar `flutter run`
- [ ] Mostrar compilación exitosa
- [ ] App iniciando en emulador

#### 4.1 Estado de Éxito
- [ ] Mostrar clima de Querétaro por defecto
- [ ] Resaltar temperatura, ícono, descripción
- [ ] Mostrar detalles (humedad, viento, presión)

#### 4.2 Estado de Búsqueda
- [ ] Buscar otra ciudad (ej: "Ciudad de México")
- [ ] Mostrar estado de carga (spinner)
- [ ] Mostrar nuevos datos

#### 4.3 Estado de Error
- [ ] Buscar ciudad inexistente (ej: "asdfgh")
- [ ] Mostrar mensaje de error
- [ ] Presionar botón "Reintentar"

#### 4.4 Validación de Entrada
- [ ] Intentar buscar con campo vacío
- [ ] Intentar caracteres especiales (ej: "<script>")
- [ ] Mostrar que se sanitiza correctamente

### 5. Ejecución en Dispositivo Físico (30 segundos)
- [ ] Conectar dispositivo físico
- [ ] Ejecutar `flutter devices`
- [ ] Ejecutar `flutter run -d [device_id]`
- [ ] Mostrar app funcionando en dispositivo real
- [ ] Realizar búsqueda exitosa

### 6. Testing de Seguridad (20 segundos)
- [ ] Abrir `SECURITY_CHECKLIST.md`
- [ ] Mostrar checklist completo
- [ ] Resaltar puntos principales:
  - HTTPS obligatorio
  - Validación de entrada
  - Sanitización de salida
  - Manejo de secretos

### 7. README y Documentación (15 segundos)
- [ ] Abrir `README.md`
- [ ] Mostrar instrucciones de instalación
- [ ] Mostrar tabla de errores HTTP
- [ ] Mostrar referencias

### 8. Cierre (10 segundos)
- [ ] Agradecer
- [ ] Mencionar enlace a repositorio
- [ ] Contacto (opcional)

---

## 🎬 Script del Video

```
[Intro]
"Hola, soy [Tu Nombre] de la Universidad Tecnológica de San Juan del Río.

Hoy les presento mi aplicación Weather App, una integración segura 
de la API REST de OpenWeatherMap siguiendo las mejores prácticas 
de OWASP.

[Código]
Como pueden ver en el código, implementé validación exhaustiva de 
entrada, sanitización de salida, y manejo seguro de la API key 
mediante variables de entorno.

El archivo .env está excluido de Git para proteger credenciales.

[Emulador]
Ahora ejecuto la app en el emulador Android. La aplicación 
carga automáticamente el clima de Querétaro.

Voy a buscar Ciudad de México... Como ven, se muestra el estado 
de carga y después los datos actualizados con temperatura, 
descripción y detalles adicionales.

Ahora pruebo con una ciudad que no existe... Excelente, maneja 
el error correctamente con un mensaje claro y opción de reintentar.

También valida la entrada - si intento usar caracteres especiales, 
se sanitizan automáticamente.

[Dispositivo]
Ahora ejecuto en mi dispositivo físico. Funciona perfectamente 
en hardware real.

[Seguridad]
Implementé todos los controles de seguridad de OWASP: HTTPS 
obligatorio, timeouts, retry exponencial, cache defensiva, 
y validación robusta.

[Cierre]
El código completo está disponible en el repositorio con 
documentación detallada. ¡Gracias por su atención!"
```

---

## 🛠️ Herramientas Recomendadas para Grabar

### Windows
- **OBS Studio** (gratuito): https://obsproject.com/
- **ShareX** (gratuito): https://getsharex.com/
- **Windows Game Bar** (integrado): Win + G

### macOS
- **QuickTime Player** (integrado)
- **OBS Studio** (gratuito)
- **ScreenFlow** (pago)

### Linux
- **OBS Studio** (gratuito)
- **SimpleScreenRecorder** (gratuito)
- **Kazam** (gratuito)

---

## ⚙️ Configuración de Grabación

- **Resolución**: 1920x1080 (1080p) o 1280x720 (720p)
- **FPS**: 30 fps mínimo
- **Audio**: Claro, sin ruido de fondo
- **Formato**: MP4 o MOV
- **Duración**: 2-3 minutos máximo
- **Tamaño**: < 100 MB (comprimir si es necesario)

---

## 📤 Cómo Subir el Video

### Opción 1: YouTube (Recomendado)
1. Subir como "No listado" o "Público"
2. Agregar título descriptivo
3. Copiar enlace y agregarlo al README

### Opción 2: Google Drive
1. Subir video a Drive
2. Clic derecho → Obtener enlace
3. Configurar como "Cualquiera con el enlace"
4. Copiar enlace y agregarlo al README

### Opción 3: Loom
1. Grabar directamente en loom.com
2. Obtener enlace compartido
3. Agregar al README

---

## 📝 Actualizar README con el Video

Agregar al final del README.md:

```markdown
## 🎥 Video de Evidencia

Puedes ver la demostración completa de la aplicación en el siguiente video:

**[Ver Video de Demostración](TU_ENLACE_AQUI)**

El video muestra:
- Ejecución en emulador Android
- Ejecución en dispositivo físico
- Estados de UI (carga, éxito, error)
- Validación y sanitización de entrada
- Manejo de errores
- Código fuente y documentación
```

---

## ✅ Checklist Final

Antes de entregar, verifica:

- [ ] Video grabado y editado
- [ ] Duración entre 2-3 minutos
- [ ] Audio claro y comprensible
- [ ] Se muestran todos los estados de UI
- [ ] Se ejecuta en emulador
- [ ] Se ejecuta en dispositivo físico
- [ ] Video subido a plataforma
- [ ] Enlace agregado al README
- [ ] Repositorio público (o acceso compartido)
- [ ] .env NO está en el repositorio
- [ ] README tiene instrucciones completas

---

**¡Listo para entregar!** 🎉
