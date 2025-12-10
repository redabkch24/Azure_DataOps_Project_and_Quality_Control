import pandas as pd
from sqlalchemy import create_engine
import urllib

params = urllib.parse.quote_plus(
    "DRIVER={ODBC Driver 18 for SQL Server};"
    "SERVER=bank-srvr.database.windows.net;"
    "DATABASE=bank-DB;"
    "UID=adminBankSrvr;"
    "PWD=sabbar2003@;"
    "Encrypt=yes;"
    "TrustServerCertificate=no;"
    "Connection Timeout=30;"
)

engine = create_engine(f"mssql+pyodbc:///?odbc_connect={params}")

df_clients = pd.read_csv("clients.csv")
df_comptes = pd.read_csv("accounts.csv")

df_clients.to_sql("clients", con=engine, if_exists="replace", index=False)
df_comptes.to_sql("accounts", con=engine, if_exists="replace", index=False)

print("Import terminé avec succès !")
