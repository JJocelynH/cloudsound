from flask import Flask
from flask_restful import Api
from controllers.foo_controller import FooGet

def register_routes(app):
    api = Api(app)
    
    api.add_resource(FooGet, '/foos')