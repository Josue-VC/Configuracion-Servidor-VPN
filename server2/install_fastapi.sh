# crea un entorno virtual con python
echo "Creando entorno virtual..."
python3 -m venv venv
source venv/bin/activate

# instala fastapi y paquetes necesarios
echo "Instalando FastAPI y dependencias..."
pip install --upgrade pip
pip install fastapi uvicorn python-multipart passlib[bcrypt] python-jose

# genera el archivo con dependencias del entorno
echo "Creando archivo requirements.txt..."
pip freeze > requirements.txt


echo "Listo. FastAPI y dependencias instaladas."
