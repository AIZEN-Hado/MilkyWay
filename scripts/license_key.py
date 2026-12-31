#!/usr/bin/env python3
"""Makes the licence key pair from the same sentence as the signing key.

    APP_SIGNING_SEED="..." python3 scripts/license_key.py PRIVATE_OUT

Prints the public key, which the app is built with. The app's admin page makes the
same private key from the sentence, so nothing here may change once keys are handed out.
"""
import hashlib
import os
import sys

from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey

LETTERS = "0123456789ABCDEFGHJKMNPQRSTVWXYZ"


def derive(sentence):
    return hashlib.pbkdf2_hmac("sha256", sentence.strip().encode("utf-8"), b"milkyway-license-v1", 600000, 32)


def public(secret):
    return Ed25519PrivateKey.from_private_bytes(secret).public_key().public_bytes_raw().hex()


def lifetime_key(secret, phone):
    """A lifetime key, for the emulator check."""
    code = int("".join(f"{LETTERS.index(c):05b}" for c in phone.replace("-", "")), 2).to_bytes(5, "big")
    body = bytes([1]) + code + bytes(2)
    data = body + Ed25519PrivateKey.from_private_bytes(secret).sign(body)
    bits = "".join(f"{b:08b}" for b in data)
    bits += "0" * (-len(bits) % 5)
    return "".join(LETTERS[int(bits[i:i + 5], 2)] for i in range(0, len(bits), 5))


if __name__ == "__main__":
    secret = derive(os.environ["APP_SIGNING_SEED"])
    fd = os.open(sys.argv[1], os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(fd, "wb") as out:
        out.write(secret)
    print(public(secret))
