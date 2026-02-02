import os
from dotenv import load_dotenv
from robot.api.deco import keyword

load_dotenv()

@keyword("Get Env Var")
def get_env_var(name, default=None):
    value = os.getenv(name, default)
    if value is None:
        raise Exception(f"Environment variable '{name}' not found")
    return value
