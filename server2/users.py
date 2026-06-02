from passlib.context import CryptContext

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

fake_users = {
    "juan": {
        "username": "juan",
        "password": pwd_context.hash("1234"),
        "role": "docente"
    },
    "ana": {
        "username": "ana",
        "password": pwd_context.hash("abcd"),
        "role": "alumno"
    }
}

def authenticate_user(username: str, password: str):
    user = fake_users.get(username)
    if not user or not pwd_context.verify(password, user["password"]):
        return None
    return {"username": username, "role": user["role"]}

