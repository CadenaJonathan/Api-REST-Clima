#!/bin/bash

echo "🔍 Verificando configuración del proyecto..."
echo ""

# Verificar Flutter
if command -v flutter &> /dev/null; then
    echo "✅ Flutter instalado: $(flutter --version | head -n 1)"
else
    echo "❌ Flutter no encontrado. Instala Flutter SDK"
    exit 1
fi

# Verificar archivo .env
if [ -f ".env" ]; then
    echo "✅ Archivo .env encontrado"
    
    # Verificar API key
    if grep -q "OPENWEATHER_API_KEY=your_api_key_here" .env; then
        echo "⚠️  API key aún no configurada en .env"
    else
        echo "✅ API key configurada"
    fi
else
    echo "❌ Archivo .env no encontrado"
    echo "   Crea uno desde .env.example:"
    echo "   cp .env.example .env"
    exit 1
fi

# Verificar dependencias
echo ""
echo "📦 Instalando dependencias..."
flutter pub get

if [ $? -eq 0 ]; then
    echo "✅ Dependencias instaladas correctamente"
else
    echo "❌ Error al instalar dependencias"
    exit 1
fi

# Análisis estático
echo ""
echo "🔎 Ejecutando análisis estático..."
flutter analyze

if [ $? -eq 0 ]; then
    echo "✅ Análisis estático completado sin errores"
else
    echo "⚠️  Se encontraron advertencias en el análisis"
fi

echo ""
echo "✅ Configuración verificada!"
echo ""
echo "Para ejecutar la app:"
echo "  flutter run"
echo ""
echo "Para listar dispositivos disponibles:"
echo "  flutter devices"
