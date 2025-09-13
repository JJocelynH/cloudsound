from flask_restful import Resource
from flask import jsonify
from services.foo_service import list_foos

class FooGet(Resource):
    def get(self):
        foos = list_foos()
        return jsonify(foos)