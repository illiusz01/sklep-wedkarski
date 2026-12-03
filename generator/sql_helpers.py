from datetime import date, datetime
from decimal import Decimal


def sql_val(value) -> str:
    """Konwertuje pojedynczą wartość z Pythona na poprawny literał SQL."""
    if value is None:
        return "NULL"
    if isinstance(value, bool):
        return "1" if value else "0"
    if isinstance(value, (int, float, Decimal)):
        return str(value)
    if isinstance(value, datetime):
        return f"'{value.strftime('%Y-%m-%d %H:%M:%S')}'"
    if isinstance(value, date):
        return f"'{value.strftime('%Y-%m-%d')}'"
    # Escapowanie pojedynczych apostrofów (np. w nazwach marek typu O'ki Tackle)
    escaped = str(value).replace("\\", "\\\\").replace("'", "''")
    return f"'{escaped}'"


def make_insert(table_name: str, columns: list[str], rows: list[tuple]) -> str:
    """Buduje wielowierszową instrukcję INSERT INTO dla podanej tabeli."""
    if not rows:
        return ""
    cols_str = ", ".join(columns)
    values_lines = []
    for row in rows:
        formatted = ", ".join(sql_val(item) for item in row)
        values_lines.append(f"    ({formatted})")
    values_str = ",\n".join(values_lines)
    return f"INSERT INTO {table_name} ({cols_str}) VALUES\n{values_str};\n"


