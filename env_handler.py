import os
from pathlib import Path

def get_variables():
    env_path = Path(__file__).parent / '.env'
    if env_path.exists():
        from dotenv import load_dotenv
        load_dotenv(env_path)
    
    # Get ALL variables with these prefixes
    return {
        k: v for k, v in os.environ.items()
        if k.startswith(('MNEMONIC_', 'ACCOUNT_', 'REKEYED_', 'RESCAN_'))
    }