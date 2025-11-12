#!/bin/bash

echo "🚀 Preparando repositorio para subir a GitHub..."
echo ""

# Verificar si Git está instalado
if ! command -v git &> /dev/null; then
    echo "❌ Git no está instalado. Instálalo desde https://git-scm.com/"
    exit 1
fi

# Inicializar Git si no existe
if [ ! -d ".git" ]; then
    echo "📦 Inicializando repositorio Git..."
    git init
    echo "✅ Repositorio inicializado"
else
    echo "✅ Repositorio Git ya existe"
fi

# Verificar que .env NO se suba
echo ""
echo "🔒 Verificando archivos sensibles..."

if [ -f ".env" ]; then
    if grep -q "^\.env$" .gitignore; then
        echo "✅ .env está en .gitignore"
    else
        echo "⚠️  Agregando .env a .gitignore..."
        echo ".env" >> .gitignore
    fi
else
    echo "⚠️  Archivo .env no encontrado (esto es normal si aún no lo has creado)"
fi

# Verificar que .env.example exista
if [ -f ".env.example" ]; then
    echo "✅ .env.example existe"
else
    echo "❌ .env.example no encontrado"
fi

# Agregar todos los archivos
echo ""
echo "📝 Agregando archivos al staging area..."
git add .

# Verificar que .env NO esté staged
if git diff --cached --name-only | grep -q "^\.env$"; then
    echo "❌ ¡PELIGRO! .env está a punto de ser commiteado"
    echo "   Ejecutando: git reset .env"
    git reset .env
    echo "✅ .env removido del staging area"
else
    echo "✅ .env NO se subirá al repositorio"
fi

# Mostrar estado
echo ""
echo "📊 Estado del repositorio:"
git status

echo ""
echo "✅ Repositorio preparado!"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Próximos pasos:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "1. Hacer commit inicial:"
echo "   git commit -m \"feat: Weather App con integración segura de API\""
echo ""
echo "2. Crear repositorio en GitHub:"
echo "   - Ve a https://github.com/new"
echo "   - Nombre: weather-app-flutter"
echo "   - Descripción: Integración segura de OpenWeatherMap API"
echo "   - Público o Privado (según prefieras)"
echo "   - NO inicialices con README (ya tienes uno)"
echo ""
echo "3. Conectar con GitHub:"
echo "   git remote add origin https://github.com/TU_USUARIO/weather-app-flutter.git"
echo "   git branch -M main"
echo "   git push -u origin main"
echo ""
echo "4. Verificar en GitHub:"
echo "   - Asegúrate que .env NO aparezca"
echo "   - Verifica que .env.example SÍ aparezca"
echo "   - Confirma que README.md se vea correctamente"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
