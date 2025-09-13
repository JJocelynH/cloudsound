from utils import execute_get_all

def list_foos():
    query = "SELECT * FROM foo;"
    return execute_get_all(query)