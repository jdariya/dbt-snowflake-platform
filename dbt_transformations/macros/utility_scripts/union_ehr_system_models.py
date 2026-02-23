import os
from table_names import table_names

def create_union_file(table_names):
    folder = r""
    file_path = os.path.join(folder, f"union_file.sql")
    with open(file_path, "w") as sql_file:
        sql_file.write("{{ config(materialized='view') }}\n\n")
        for table in table_names:
            sql_file.write("\n(SELECT id FROM {{ref('" + table.lower() + "')}} LIMIT 1)\nUNION ALL")
            if table in table_names[-1]:
                sql_file.write("\n(SELECT id FROM {{ref('" + table.lower() + "')}} LIMIT 1)")

def main():
    # List of table names
    tables = table_names

    create_union_file(tables)

if __name__ == "__main__":
    main()