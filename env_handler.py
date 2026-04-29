import os

def get_variables():
    # Get ALL variables with these prefixes from environment (GitHub Secrets)
    return {
        k: v for k, v in os.environ.items()
        if k.startswith(('MNEMONIC_', 'ACCOUNT_', 'REKEYED_', 'RESCAN_'))
    }