import pandas as pd
import subprocess
import sys

########## VARIABLES #############
parsed_logs = []
option_name = ""
column_name = ""
nginx_log_file = "nginx.log"
nginx_log_file_csv = "nginx.csv"
commit_message = "add " + nginx_log_file_csv + " file"

columns = [
    "request_ip", "request_date", "req_method", "req_target", "req_protoc", "request_status", "request_bytes", 
    "request_address", "request_device", "request_length", "request_resp_time", 
    "dest_name", "response_headers", "response_ip_port", "response_length", 
    "response_time", "response_status", "request_id"
]

########## ARGUMENTS PROCESSING ##########
if len(sys.argv) == 3:
    if sys.argv[1] == "sort":
        option_name = sys.argv[1]
        column_name = sys.argv[2]
        #create commit message specific to sort column
        nginx_log_file_sorted = "nginx-sorted-by-" + column_name + ".csv"
        commit_message_sorted = "add " + nginx_log_file_sorted + " file"
    else:
        sys.exit("Incorrect arguments. Usage: python log-parsing.py [sort] [column]")
elif len(sys.argv) == 1:
    print("No options specified, continue without sorting.")
else:
    sys.exit("Incorrect number of arguments. Usage: python log-parsing.py [sort] [column]")

######## MAIN LOGIC #############
def log_parser(line: str) -> list:
    split_line = line.split('"')
    req_ip = split_line[0].split()[0]
    req_date = split_line[0].replace(']', '[').split('[')[1]
    req_method = split_line[1].split()[0]
    req_target = split_line[1].split()[1]
    req_protoc = split_line[1].split()[2]
    req_status = split_line[2].split()[0]
    req_bytes = split_line[2].split()[1]
    req_address = split_line[3]
    req_device = split_line[5]
    req_length, req_resp_time, dest_name, resp_headers, resp_ip_port, resp_length, resp_time, resp_status, req_id = split_line[6].split()
    return [req_ip, req_date, req_method, req_target, req_protoc, req_status, req_bytes, req_address, req_device, req_length, req_resp_time, dest_name, resp_headers, resp_ip_port, resp_length, resp_time, resp_status, req_id]

file = open(nginx_log_file, "r")
line = file.readline()
while line:
    parsed_line = log_parser(line)
    parsed_logs.append(parsed_line)
    line = file.readline()
file.close()
df = pd.DataFrame(parsed_logs, columns=columns)
csv_file = df.to_csv(nginx_log_file_csv, index=False)
print("Converted to csv")

if option_name == "sort":
    df = pd.read_csv(nginx_log_file_csv)
    try:
        df_sorted = df.sort_values(by=column_name, ascending=False)
    except KeyError:
        sys.exit("Column you've specified doesn't exist.")
    df_sorted.to_csv(nginx_log_file_sorted, index=False)
    print("Sorted and saved to csv")
    subprocess.run (["git", "add", nginx_log_file_sorted])
    subprocess.run (["git", "commit", "-m", commit_message_sorted])
    print("Saved to Git")

else:
    subprocess.run (["git", "add", nginx_log_file_csv])
    subprocess.run (["git", "commit", "-m", commit_message])
    print("Saved to Git")

