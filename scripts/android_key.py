#!/usr/bin/env python3
"""Makes the APK signing key from a sentence: the same sentence gives the same certificate.

    APP_SIGNING_SEED="..." KEY_PASSWORD="..." python3 scripts/android_key.py OUT.p12

Android only updates an app when the new file is signed with the same certificate, so
nothing here may change once an APK has been handed out. Needs the package "cryptography".
"""
import datetime
import os
import sys

from cryptography import x509
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import ec
from cryptography.hazmat.primitives.kdf.scrypt import Scrypt
from cryptography.hazmat.primitives.serialization import pkcs12
from cryptography.x509.oid import NameOID

MIN_SEED = 24
# Order of the P-256 group.
ORDER = 0xFFFFFFFF00000000FFFFFFFFFFFFFFFFBCE6FAADA7179E84F3B9CAC2FC632551


def fail(message):
    print(message, file=sys.stderr)
    sys.exit(2)


def make_key(seed):
    raw = Scrypt(salt=b"milkyway-signing-v1", length=48, n=2**15, r=8, p=1).derive(seed.encode("utf-8"))
    return ec.derive_private_key(int.from_bytes(raw, "big") % (ORDER - 1) + 1, ec.SECP256R1())


def make_certificate(key):
    name = x509.Name([x509.NameAttribute(NameOID.COMMON_NAME, "Milky Way")])
    builder = (
        x509.CertificateBuilder()
        .subject_name(name)
        .issuer_name(name)
        .public_key(key.public_key())
        .serial_number(1)
        .not_valid_before(datetime.datetime(2026, 1, 1, tzinfo=datetime.timezone.utc))
        .not_valid_after(datetime.datetime(2076, 1, 1, tzinfo=datetime.timezone.utc))
    )
    # A normal ECDSA signature is random; a deterministic one keeps the bytes the same.
    return builder.sign(key, hashes.SHA256(), ecdsa_deterministic=True)


def main():
    if len(sys.argv) != 2:
        fail("usage: android_key.py OUT.p12")
    seed = os.environ.get("APP_SIGNING_SEED", "").strip()
    if len(seed) < MIN_SEED:
        fail(f"APP_SIGNING_SEED must be a sentence of at least {MIN_SEED} characters")
    password = os.environ.get("KEY_PASSWORD", "")
    if not password:
        fail("KEY_PASSWORD is not set")

    key = make_key(seed)
    cert = make_certificate(key)
    data = pkcs12.serialize_key_and_certificates(
        b"milkyway", key, cert, None, serialization.BestAvailableEncryption(password.encode("utf-8"))
    )
    fd = os.open(sys.argv[1], os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(fd, "wb") as out:
        out.write(data)
    print("Certificate SHA-256:", cert.fingerprint(hashes.SHA256()).hex(":").upper())


if __name__ == "__main__":
    main()
