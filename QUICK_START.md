# ⚡ Inicio Rápido - Weather App

## 🎯 En 5 Minutos

### 1. Descargar y Extraer
```bash
# Extraer el proyecto
tar -xzf weather_app.tar.gz
cd weather_app
```

### 2. Obtener API Key (2 min)
1. Ve a: https://openweathermap.org/api
2. Haz clic en "Sign Up" (gratis)
3. Confirma tu email
4. Ve a "API keys" en tu perfil
5. Copia la key

### 3. Configurar .env (30 seg)
```bash
# Copiar template
cp .env.example .env

# Editar .env (puedes usar nano, vim, o tu editor favorito)
nano .env

# Pegar tu API key:
OPENWEATHER_API_KEY=tu_api_key_aqui

# Guardar: Ctrl+O, Enter, Ctrl+X
```

### 4. Instalar Dependencias (1 min)
```bash
flutter pub get
```

### 5. Ejecutar (30 seg)
```bash
# En emulador
flutter run

# O en dispositivo físico
flutter devices
flutter run -d <device_id>
```

---

## 🎥 Grabar Video de Evidencia

### Script de 2 Minutos

**[0:00-0:10] Intro**
"Hola, presentó Weather App, integración segura de OpenWeatherMap API"

**[0:10-0:30] Código**
"Implementé validación de entrada, sanitización y manejo seguro de API keys en .env"

**[0:30-1:00] Emulador**
"Ejecuto en emulador. Muestra estados: carga, éxito, error. Valida entrada correctamente"

**[1:00-1:30] Dispositivo**
"Ahora en dispositivo físico. Funciona perfectamente"

**[1:30-1:50] Seguridad**
"Cumple 10/10 controles OWASP: HTTPS, timeouts, retry, sanitización"

**[1:50-2:00] Cierre**
"Código en GitHub. Documentación completa. Gracias"

---

## 📤 Subir a GitHub

### Comandos Rápidos

```bash
# 1. Inicializar Git
git init
git add .
git commit -m "feat: Weather App segura con OpenWeatherMap"

# 2. Crear repo en GitHub.com
# Nombre: weather-app-flutter

# 3. Conectar y subir
git remote add origin https://github.com/TU_USUARIO/weather-app-flutter.git
git branch -M main
git push -u origin main
```

---

## ✅ Checklist Antes de Entregar

- [ ] Código compila sin errores
- [ ] .env NO está en GitHub
- [ ] Video grabado y subido
- [ ] Enlace de video en README
- [ ] Repositorio público o compartido
- [ ] Probado en emulador
- [ ] Probado en dispositivo físico

---

## 📱 Probar Rápidamente

### Casos de Prueba (2 min)

1. ✅ **Ciudad válida**: "Querétaro" → Debe mostrar clima
2. ❌ **Ciudad inexistente**: "asdfgh" → Debe mostrar error 404
3. ⚠️ **Campo vacío**: "" → Debe mostrar mensaje de validación
4. 🔄 **Reintentar**: Presionar botón → Debe intentar de nuevo

---

## 🆘 Problemas Comunes

### "API Key no configurada"
- Verifica que .env existe
- Verifica que contiene: `OPENWEATHER_API_KEY=tu_key`

### "Ciudad no encontrada"
- Verifica ortografía
- Intenta agregar país: "Paris,FR"

### Error de compilación
```bash
flutter clean
flutter pub get
flutter run
```

---

## 📂 Archivos Importantes

```
📱 CÓDIGO
  lib/main.dart                  # Entry point
  lib/services/weather_service.dart  # API client
  lib/screens/weather_screen.dart    # UI

📚 DOCUMENTACIÓN  
  README.md                      # Lee esto primero
  ENTREGA.md                     # Para entregar
  VIDEO_GUIDE.md                 # Para grabar

🔒 SEGURIDAD
  .env.example                   # Template
  .gitignore                     # Protege .env
  SECURITY_CHECKLIST.md          # OWASP
```

---

## 🎯 Enlaces Útiles

- **Flutter**: https://docs.flutter.dev
- **OpenWeatherMap**: https://openweathermap.org/api
- **OWASP**: https://owasp.org
- **Postman**: https://www.postman.com

---

## 💡 Comandos Útiles

```bash
# Ver dispositivos disponibles
flutter devices

# Ver logs en tiempo real
flutter logs

# Hot reload (durante desarrollo)
# Presiona 'r' en consola

# Limpiar build
flutter clean

# Actualizar dependencias
flutter pub get

# Verificar análisis estático
flutter analyze

# Ejecutar script de verificación
./setup_check.sh
```

---

## 🚀 ¡Listo!

Con estos pasos rápidos, tu proyecto estará funcionando en menos de 5 minutos.

Para más detalles, consulta:
- **README.md** - Documentación completa
- **ENTREGA.md** - Requisitos cumplidos
- **VIDEO_GUIDE.md** - Cómo grabar evidencia

**¡Éxito!** 🎉
