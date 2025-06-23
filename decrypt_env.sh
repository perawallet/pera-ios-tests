#!/bin/bash
# Decrypts .env.enc for usage

ENCRYPTED_FILE=".env.enc"
OUTPUT_FILE=".env"

# Verify file exists
[ -f "$ENCRYPTED_FILE" ] || { echo "Error: $ENCRYPTED_FILE not found"; exit 1; }

# Decrypt (password from CI secrets or manual input)
if [ -n "$ENV_PASSWORD" ]; then
  # Automated mode (CI/CD)
  openssl aes-256-cbc -d -salt -pbkdf2 -iter 10000 \
    -in "$ENCRYPTED_FILE" \
    -out "$OUTPUT_FILE" \
    -pass pass:"$ENV_PASSWORD"
else
  # Interactive mode (local/dev)
  read -sp "Enter password: " password
  echo
  openssl aes-256-cbc -d -salt -pbkdf2 -iter 10000 \
    -in "$ENCRYPTED_FILE" \
    -out "$OUTPUT_FILE" \
    -pass pass:"$password"
fi

# Secure permissions
chmod 600 "$OUTPUT_FILE"
echo "🔓 Decrypted to $OUTPUT_FILE"