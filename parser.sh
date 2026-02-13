#!/usr/bin/env bash

# USAGE: ./parser.sh [sort] [column_name] 
# Sorting is optional
# Should be run on Linux or WSL
# Make script executable: chmod 770 parser.sh

nginx_log="./nginx.log"
nginx_csv="./nginx_sh.csv"
nginx_sorted="./nginx_sh_sorted_by_$2.csv"
# associative array for sorting
declare -A columns=(["req_ip,"]=1 
                    ["req_date"]=2 
                    ["req_method"]=3 
                    ["req_url"]=4 
                    ["req_protocol"]=5 
                    ["req_status"]=6 
                    ["req_bytes"]=7
                    ["req_addr"]=8
                    ["req_dev"]=9
                    ["req_length"]=10
                    ["req_resp_time"]=11
                    ["dest_name"]=12
                    ["resp_headers"]=13
                    ["resp_ip_port"]=14
                    ["resp_length"]=15
                    ["resp_time"]=16
                    ["resp_status"]=17
                    ["req_id"]=18)

# write headers for columns
echo "req_ip,req_date,req_method,req_url,req_protocol,req_status,req_bytes,req_addr,req_dev,req_length,req_resp_time,dest_name,resp_headers,resp_ip_port,resp_length,resp_time,resp_status,req_id" > "$nginx_csv"


# read file and parse elements from string. awk is used as it deals with leading and trailing spaces better then cut
echo "################# Start parsing ###################"
while IFS= read -r line; do
    req_ip=$(cut -f1 -d" " <<< $line)
    req_date=$(cut -f1 -d'"' <<< $line | awk '{print $4,$5}') #cut -f4,5 -d " "
    req_method=$(cut -f2 -d'"' <<< $line | awk '{print $1}') #cut -f1 -d " "
    req_url=$(cut -f2 -d'"' <<< $line | awk '{print $2}') #cut -f2 -d " "
    req_protocol=$(cut -f2 -d'"' <<< $line | awk '{print $3}') #cut -f3 -d " "
    req_status=$(cut -f3 -d'"' <<< $line | awk '{print $1}') #cut -f2 -d" "
    req_bytes=$(cut -f3 -d'"' <<< $line | awk '{print $2}') #cut -f3 -d" ")
    req_addr=$(cut -f4 -d'"' <<< $line)
    req_dev=$(cut -f6 -d'"' <<< $line)
    req_length=$(cut -f7 -d'"' <<< $line | awk '{print $1}')
    req_resp_time=$(cut -f7 -d'"' <<< $line | awk '{print $2}')
    dest_name=$(cut -f7 -d'"' <<< $line | awk '{print $3}')
    resp_headers=$(cut -f7 -d'"'  <<< $line | awk '{print $4}')
    resp_ip_port=$(cut -f7 -d '"' <<< $line | awk '{print $5}')
    resp_length=$(cut -f7 -d '"' <<< $line | awk '{print $6}')
    resp_time=$(cut -f7 -d '"' <<< $line | awk '{print $7}')
    resp_status=$(cut -f7 -d '"' <<< $line | awk '{print $8}')
    req_id=$(cut -f7 -d '"' <<< $line | awk '{print $9}')

    # write elements into the file
    printf "%s,%s,%s,%s,%s,%s,%s,%s,\"%s\",%s,%s,%s,%s,%s,%s,%s,%s,%s\n" "$req_ip" "$req_date" "$req_method" "$req_url" "$req_protocol" "$req_status" "$req_bytes" "$req_addr" "$req_dev" "$req_length" "$req_resp_time" "$dest_name" "$resp_headers" "$resp_ip_port" "$resp_length" "$resp_time" "$resp_status" "$req_id" >> "$nginx_csv"
done < "$nginx_log"
echo "################# Complete parsing #################"


echo "########## Add $nginx_log file to Git #############"
git add "$nginx_csv"; git commit -m "add $nginx_csv file"


# sort by column specified as the second positional argument. done in descending order (-r)
if [ "$1" = "sort" ]; then
    echo "################# Start sorting ###################"
    sort -k"${columns[$2]}" -n -r -t, "$nginx_csv" > "$nginx_sorted"
    echo "################# Complete sorting ###################"
    echo "########## Add $nginx_sorted file to Git #############"
    git add "$nginx_sorted"; git commit -m "add $nginx_sorted file"
fi
