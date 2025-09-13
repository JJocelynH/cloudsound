from flask import Flask
from routes import register_routes
from utils import execute_schema
from mangum import Mangum

app = Flask(__name__)
register_routes(app)
handler = Mangum(app)

if __name__ == '__main__':
    schema_file_path = "../database/schema.sql"
    execute_schema(schema_file_path)

    app.run(debug=True)