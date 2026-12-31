#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file=${logs_folder}/${0}.log
domain_name="aparnadevops.online"
script_dir=$(dirname "$(realpath "$0")")
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"
if [ $user_id -ne 0 ]; then
    echo "please run the script with sudo access.."
    exit 1
fi

mkdir -p "$logs_folder"

echo "script started execution at $(date '+%F %T')" 

timestamp(){
    date "+%F %T"
}


validate(){
    if [ $1 -ne 0 ]; then
        echo -e "$(timestamp) [ERROR] ${2}...${R}FAILED${N}" | tee -a $logs_file
        exit 1
    else
        echo -e "$(timestamp) [INFO] ${2}...${G}SUCCESS${N}" | tee -a $logs_file
        
    fi
}

echo "$(timestamp) [INFO] ===== Script started execution ======" | tee -a $logs_file


dnf module disable nodejs -y &>> $logs_file
dnf module enable nodejs:24 -y &>> $logs_file
dnf install nodejs -y &>> $logs_file
validate $? "Installing NodeJS 24"

id roboshop &>> $logs_file
if [ $? -ne 0 ]; then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>> $logs_file
    validate $? "Creating  system user"
else
    echo -e "$(timestamp) [INFO] system user roboshop already exists...${Y}SKIPPING${N}" | tee -a $logs_file
fi

rm -rf /app &>> $logs_file
validate $? "Removing existing /app directory"

mkdir -p /app 
validate $? "Creating /app directory"

curl -L -o /tmp/catalogue.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/catalogue-v4.zip
validate $? "Downloading catalogue zip file"

cd /app
unzip /tmp/catalogue.zip -d /app &>> $logs_file
validate $? "Unzipping catalogue"

npm install &>> $logs_file
validate $? "Installing NodeJS dependencies"

sed -i -e "s/DOMAIN_NAME/$domain_name/g" "$script_dir/catalogue.service"
cp "$script_dir/catalogue.service" /etc/systemd/system/catalogue.service


systemctl daemon-reload &>> $logs_file
systemctl enable catalogue
systemctl start catalogue &>> $logs_file
validate $? "Starting and enabling catalogue service"

cp "$script_dir/mongo.repo" /etc/yum.repos.d/mongo.repo
validate $? "Adding mongo repo"

dnf install mongodb-mongosh -y &>> $logs_file
validate $? "Installing MongoDB client"

mongosh --host "mongodb.$domain_name" </app/db/master-data.js
validate $? "loading products"


echo "$(timestamp) [INFO] time taken is $SECONDS seconds"
echo "$(timestamp) [INFO] ===== Script started execution ======" | tee -a $logs_file
