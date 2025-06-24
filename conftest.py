from dotenv import load_dotenv
import os
import pytest
import sys
from pathlib import Path

# Load environment variables BEFORE any Robot Framework code runs
def load_env_vars():
    env_path = Path(__file__).parent / '.env'
    if env_path.exists():
        load_dotenv(env_path, override=True)
        print(f"✅ Loaded environment from: {env_path}")
        
        # Debug: Print all variables (mask sensitive values)
        print("\nCurrent Environment Variables:")
        for var in sorted(os.environ):
            if "MNEMONIC" in var or "SECRET" in var:
                print(f"{var}: {'*' * 8} (masked)")
            else:
                print(f"{var}: {os.getenv(var)}")
    else:
        print("⚠️ Warning: No .env file found")

load_env_vars()


# PROJECT_ROOT = Path(__file__).parent
# sys.path.append(str(PROJECT_ROOT))

# def pytest_configure():
#     # Load environment from .env in project root
#     env_path = PROJECT_ROOT / '.env'
#     if env_path.exists():
#         load_dotenv(env_path, override=True)
#         print(f"Loaded environment from: {env_path}")
        
#         # Verify and print all MNEMONIC_ variables
#         for var, value in os.environ.items():
#             if var.startswith('MNEMONIC_'):
#                 print(f"{var}={value[:3]}...")  # Print first 3 chars for security
#     else:
#         print("Warning: No .env file found")

#     # Verify required variables exist
#     required_vars = ['MNEMONIC_24_WORD', 'MNEMONIC_25_WORD']
#     missing_vars = [var for var in required_vars if var not in os.environ]
    
#     if missing_vars:
#         pytest.exit(f"Missing required environment variables: {', '.join(missing_vars)}")