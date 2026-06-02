from fastapi import FastAPI, Depends, HTTPException, UploadFile, File
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm
from fastapi.openapi.utils import get_openapi
from auth import create_access_token, verify_token
from users import authenticate_user
from video_utils import list_videos, save_video, stream_video
from fastapi.middleware import Middleware
from fastapi.middleware.trustedhost import TrustedHostMiddleware

app = FastAPI(middleware=[
    Middleware(TrustedHostMiddleware, allowed_hosts=["*"])
])

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="login")

# Personalizar el esquema OpenAPI para mostrar el botón Authorize
def custom_openapi():
    if app.openapi_schema:
        return app.openapi_schema
    openapi_schema = get_openapi(
        title="API Streaming Educativo",
        version="1.0.0",
        description="Documentación de la API con autenticación JWT",
        routes=app.routes,
    )
    openapi_schema["components"]["securitySchemes"] = {
        "OAuth2PasswordBearer": {
            "type": "http",
            "scheme": "bearer",
            "bearerFormat": "JWT",
        }
    }
    for path in openapi_schema["paths"].values():
        for method in path.values():
            method["security"] = [{"OAuth2PasswordBearer": []}]
    app.openapi_schema = openapi_schema
    return app.openapi_schema

app.openapi = custom_openapi

# Verificar token y obtener usuario actual
def get_current_user(token: str = Depends(oauth2_scheme)):
    user = verify_token(token)
    if not user:
        raise HTTPException(status_code=401, detail="Token inválido")
    return user

# Middleware para requerir un rol específico
def require_role(required_role: str):
    def role_checker(user: dict = Depends(get_current_user)):
        if user["role"] != required_role:
            raise HTTPException(status_code=403, detail="No autorizado")
        return user
    return role_checker

# Login y generación de token
@app.post("/login")
def login(form_data: OAuth2PasswordRequestForm = Depends()):
    user = authenticate_user(form_data.username, form_data.password)
    if not user:
        raise HTTPException(status_code=401, detail="Credenciales incorrectas")
    token = create_access_token(user)
    return {"access_token": token, "token_type": "bearer"}

# Subida de video (solo para docentes)
@app.post("/upload")
async def upload_video(file: UploadFile = File(...), user=Depends(require_role("docente"))):
    # Enforce size limit programmatically (optional)
    MAX_SIZE = 100 * 1024 * 1024  # 100MB
    if file.size > MAX_SIZE:
        raise HTTPException(status_code=413, detail="File too large")
    
    save_video(file)
    return {"msg": "Video subido con éxito"}

# Listado de videos
@app.get("/videos")
def get_videos(user=Depends(get_current_user)):
    return {"videos": list_videos()}

# Reproducción de un video específico
@app.get("/stream/{filename}")
async def stream(filename: str, user=Depends(get_current_user)):
    return await stream_video(filename)

