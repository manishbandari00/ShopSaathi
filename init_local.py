"""Create fresh local secrets for a checkout without replacing existing ones."""
from pathlib import Path
from secrets import token_urlsafe

target = Path(__file__).resolve().parent / "shopsaathi_server/config/passwords.yaml"
if target.exists():
    raise SystemExit("Keeping existing passwords.yaml")
with target.open("x", encoding="utf8") as out:
    for mode in ("development", "test"):
        print(mode + ":", file=out)
        for name in ("database", "serviceSecret", "emailSecretHashPepper",
                     "jwtHmacSha512PrivateKey", "jwtRefreshTokenHashPepper"):
            print(f"  {name}: '{token_urlsafe(48)}'", file=out)
print("Created local development and test secrets.")
