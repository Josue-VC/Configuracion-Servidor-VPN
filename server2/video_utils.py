import os
import httpx
from fastapi.responses import FileResponse, JSONResponse
from fastapi import HTTPException

VIDEO_PATH = "/mnt/contenido-educativo"

NGINX_STREAM_URL = "http://stream.yael.universidad.local:8080/videos/";

def list_videos():
    return [f for f in os.listdir(VIDEO_PATH) if f.endswith(".mp4")]

def save_video(file):
    CHUNK_SIZE = 1024 * 1024  # 1MB chunks
    with open(f"{VIDEO_PATH}/{file.filename}", "wb") as buffer:
        while chunk := file.file.read(CHUNK_SIZE):
            buffer.write(chunk)

async def stream_video(filename: str):
    # Check if file exists locally first
    filepath = f"{VIDEO_PATH}/{filename}"
    if not os.path.exists(filepath):
        raise HTTPException(status_code=404, detail="Video not found")

    # Make request to NGINX stream server to check availability
    stream_url = f"{NGINX_STREAM_URL}{filename}"

    try:
        async with httpx.AsyncClient() as client:
            response = await client.head(stream_url)
            if response.status_code == 200:
                return JSONResponse(
                    content={
                        "message": "Hey, resource found!",
                        "instructions": "Grab the VLC app, go under 'Media' > 'Open Network Stream' and paste this URL",
                        "stream_url": stream_url
                    }
                )
            else:
                raise HTTPException(
                    status_code=response.status_code,
                    detail=f"Stream server returned status {response.status_code}"
                )
    except httpx.RequestError as e:
        raise HTTPException(
            status_code=503,
            detail=f"Could not connect to stream server: {str(e)}"
        )
