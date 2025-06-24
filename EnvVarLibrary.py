import os
from robot.libraries.BuiltIn import BuiltIn

class EnvVarLibrary:
    """Dynamic environment variable fetcher"""
    
    ROBOT_LIBRARY_SCOPE = 'GLOBAL'
    
    def get_env_var(self, name):
        """Get any environment variable dynamically"""
        value = os.getenv(name)
        if value is None:
            BuiltIn().log(f"⚠️ Environment variable {name} not found", level='WARN')
        return value