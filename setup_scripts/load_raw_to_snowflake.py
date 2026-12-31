import os
from pathlib import Path

import pandas as pd
import snowflake.connector
from snowflake.connector.pandas_tools import write_pandas

# Resolve paths relative to the repo root so the script works from any cwd
BASE_DIR = Path(__file__).resolve().parent.parent
DATA_DIR = BASE_DIR / "data"

# Must match the objects created in setup_scripts/*.sql and ~/.dbt/profiles.yml.
# Uses the same key-pair auth as dbt (user dbt + DBT_PRIVATE_KEY from .env),
# since the account has no SAML SSO configured for externalbrowser auth.
ACCOUNT = "ZSNUBKS-PD39454"
USER = "DBT"
ROLE = "TRANSFORM"
WAREHOUSE = "COMPUTE_WH"
DATABASE = "BANK_PROD"
SCHEMA = "RAW"
ENV_FILE = BASE_DIR / ".env"


def load_private_key() -> str:
    key = os.environ.get("DBT_PRIVATE_KEY")
    if key:
        return key.replace("\\n", "\n")

    if not ENV_FILE.exists():
        raise FileNotFoundError(f".env file not found: {ENV_FILE}")

    text = ENV_FILE.read_text(encoding="utf-8")
    marker = "DBT_PRIVATE_KEY="
    if marker not in text:
        raise KeyError(f"DBT_PRIVATE_KEY not found in {ENV_FILE}")

    value = text.split(marker, 1)[1].lstrip()
    quote = value[:1]
    if quote in ('"', "'"):
        # .env value is quoted and spans multiple lines
        value = value[1:].split(quote, 1)[0]
    else:
        value = value.splitlines()[0].strip()
    return value.replace("\\n", "\n")

# 3M-row files (transactions, card_transactions) are uploaded in chunks to
# keep memory/upload size reasonable.
CHUNK_SIZE = 200_000

FILES = [
    "accounts",
    "branches",
    "card_transactions",
    "cards",
    "customers",
    "employees",
    "loan_payments",
    "loans",
    "support_tickets",
    "transactions",
]

conn = snowflake.connector.connect(
    account=ACCOUNT,
    user=USER,
    authenticator="SNOWFLAKE_JWT",
    private_key=load_private_key(),
    role=ROLE,
    warehouse=WAREHOUSE,
    database=DATABASE,
    schema=SCHEMA,
    enable_server_session_keep_alive_auto_detection=True,
)

try:
    cur = conn.cursor()
    cur.execute(f"CREATE SCHEMA IF NOT EXISTS {DATABASE}.{SCHEMA}")
    cur.execute(f"USE SCHEMA {DATABASE}.{SCHEMA}")

    for name in FILES:
        path = DATA_DIR / f"{name}.csv"
        if not path.exists():
            raise FileNotFoundError(f"CSV not found: {path}")

        print(f"Reading {path.name}...", flush=True)
        df = pd.read_csv(path)
        df.columns = [c.strip().upper() for c in df.columns]

        table_name = name.upper()
        success, nchunks, nrows, _ = write_pandas(
            conn=conn,
            df=df,
            table_name=table_name,
            database=DATABASE,
            schema=SCHEMA,
            chunk_size=CHUNK_SIZE,
            compression="gzip",
            parallel=4,
            quote_identifiers=False,
            auto_create_table=True,
            overwrite=True,
        )

        if not success or nrows != len(df):
            raise RuntimeError(
                f"{table_name}: load failed (success={success}, loaded={nrows}, expected={len(df)})"
            )

        print(
            f"{table_name}: success={success}, chunks={nchunks}, rows={nrows:,}",
            flush=True,
        )
finally:
    conn.close()
