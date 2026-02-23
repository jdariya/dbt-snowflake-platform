import os
from table_names import table_names

def create_history_file(source_env, table_name):
    table_lower = table_name.lower()
    folder = r""
    file_path = os.path.join(folder, f"{table_lower}_history.sql")
    table_name_str = repr(table_name) 
    with open(file_path, "w") as sql_file:
        sql_file.write('{'+f"{{create_history_table({source_env}, {table_name_str}, 'ID')}}"+ '}')

# def create_active_file(source_env, table_name, table_string):
#     table_lower = table_name.lower()
#     folder = r"path/to/folder"
#     file_path = os.path.join(folder, f"{table_lower}_vw.sql")
#     alias_string = repr(table_name).lower()
#     # history_file = f"{table_name}_history"
#     # history_string = repr(history_file).lower()
#     table_name_str = repr(table_name)
#     with open(file_path, "w") as sql_file:
#         sql_file.write('{'+f'{{ config(alias={alias_string}) }}'+'}\n')
#         sql_file.write('{'+f"{{create_active_table({source_env}, {table_name_str})}}"+'}')

# def create_incremental(source_env, table_name, table_string, unique_key_param):
#     table_lower = table_name.lower()
#     folder = r"path/to/folder"
#     file_name = f"{table_lower}_condensed.sql"
#     file_path = os.path.join(folder, file_name)
#     with open(file_path, "w") as sql_file:
#         sql_file.write('{'+f"{{create_incremental({source_env}, {table_string}, {unique_key_param})}}"+'}')
#     return file_name

def main():
    # List of table names
    tables = table_names

    source_env = "'EHR_SYSTEM'" 

    unique_key = 'id'

    # Create SQL files for each table
    for table_name in tables:
        table_string = repr(table_name)
        # file_name = create_incremental(source_env, table_name, table_string, unique_key)
        # # table_vw = table_name + '_VW'
        # table_string = repr(table_vw)
        create_history_file(source_env, table_name)
        # create_active_file(source_env, table_name, table_string)

if __name__ == "__main__":
    main()