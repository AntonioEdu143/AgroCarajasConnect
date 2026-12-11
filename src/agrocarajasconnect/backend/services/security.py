from hashlib import pbkdf2_hmac, sha256
from hmac import compare_digest
from secrets import token_bytes

_ITERATIONS = 600_000
_DUMMY_HASH = f"pbkdf2_sha256${_ITERATIONS}${'00' * 16}${'00' * 32}"


def normalize_document(value: str) -> str:
    return value.translate(str.maketrans("", "", ".-/ \t"))


def _derive_password(password: str, salt: bytes, iterations: int) -> bytes:
    return pbkdf2_hmac("sha256", password.encode(), salt, iterations)


def hash_password(password: str) -> str:
    salt = token_bytes(16)
    digest = _derive_password(password, salt, _ITERATIONS)
    return f"pbkdf2_sha256${_ITERATIONS}${salt.hex()}${digest.hex()}"


def password_matches(password: str, encoded: str | None) -> bool:
    algorithm, iterations, raw_salt, raw_digest = (encoded or _DUMMY_HASH).split("$")
    if algorithm != "pbkdf2_sha256":
        return False
    digest = _derive_password(password, bytes.fromhex(raw_salt), int(iterations))
    return compare_digest(digest, bytes.fromhex(raw_digest)) and encoded is not None


def hash_token(token: str) -> str:
    return sha256(token.encode()).hexdigest()
