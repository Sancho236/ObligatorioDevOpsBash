import boto3

# Instancias
rds = boto3.client("rds")
ssm = boto3.client("ssm")
ec2 = boto3.client("ec2")
s3 = boto3.client("s3")
secretmanager = boto3.client("secretsmanager")

##### SECURITY GROUP EC2 #####
# Creo security Group
response = ec2.create_security_group(
        GroupName= "sg_obligatorio2_ec2",
        Description="Permitir trafico tcp entrante desde cualquier IP"
)
sg_id = response["GroupId"]

# Autorizo trafico tcp entrante en puerto 8080
ec2.authorize_security_group_ingress(
    GroupId=sg_id,
    IpPermissions=[
        {
            'IpProtocol': 'tcp',
            'FromPort': 8080,
            'ToPort': 8080,
            'IpRanges': [{'CidrIp': '0.0.0.0/0'}]
        }
    ]
)

##### Security Group RDS #####
# Creo security Group
response = ec2.create_security_group(
        GroupName= "sg_obligatorio_rds",
        Description="Permitir trafico tcp entrante en puerto 5432 vinculado al sg EC2"
)
sg_id_rds = response["GroupId"]

# Autorizo trafico tcp entrante en puerto 5432 vinculado al sg EC2
ec2.authorize_security_group_ingress(
    GroupId=sg_id_rds,
    IpPermissions=[
        {
            'IpProtocol': 'tcp',
            'FromPort': 5432,
            'ToPort': 5432,
            'UserIdGroupPairs': [
                {
                    'GroupId': sg_id
                }
            ]
        }
    ]
)

##### RDS #####
# Variables nombres
DB_Id="obligatorio1"
DB_User="DB_Admin"
DB_Name="obligatorio1"

# Contraseña
db_pass =  open("DB_pass.txt", 'r').read().strip()

# Try para no crear la instancia una segunda vez sin querer
try:

# Creo instancia
    response = rds.create_db_instance(
        DBInstanceIdentifier= DB_Id,
        DBName= DB_Name,
        DBInstanceClass= "db.t3.micro",
        Engine= "postgres",
        MasterUsername=DB_User,
        MasterUserPassword= db_pass,
        AllocatedStorage=20,
        VpcSecurityGroupIds=[sg_id_rds]
    )
    print("Database creada correctamente.")
except rds.exceptions.DBInstanceAlreadyExistsFault:
    print("La instancia ya existe.")

# Waiter para que el db esté funcionando antes de seguir
rds_id = response["DBInstance"]["DBInstanceIdentifier"]
rds.get_waiter("db_instance_available").wait(DBInstanceIdentifier=rds_id)
print("RDS Data Base está lista")

response = rds.describe_db_instances(DBInstanceIdentifier=DB_Id)
endpoint = response['DBInstances']['Endpoint']['Address']

##### SSM PARA AMI DE INSTANCIA EC2 #####

response = ssm.get_parameters(
    Names=[
        '/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64'
    ]
)

ami = response["Parameters"][0]["Value"]

##### S3 PARA APLICACIÓN #####
s3.create_bucket(Bucket="aplicacion-obligatorio-334480")
s3.upload_file("../catalogo-checkout-0.0.1-SNAPSHOT.war", "aplicacion-obligatorio-334480", "aplicacion-s3-1")

# Waiter
s3.head_bucket(
    Bucket="aplicacion-obligatorio-334480"
)
print("Bucket subido correctamente")

##### EC2 #####
#Creo instancia
response = ec2.run_instances(
    ImageId=ami,
    MinCount=1,
    MaxCount=1,
    InstanceType="t2.micro",
    SecurityGroups=[sg_id],
    UserData=f"""#!/bin/bash
    sudo dnf update -y
    sudo dnf install -y java-17-amazon-corretto java-17-amazon-corretto-devel maven unzip awscli wget tar
    
    cd /tmp
    TOMCAT_VERSION=10.1.53
    wget https://archive.apache.org/dist/tomcat/tomcat-10/v${TOMCAT_VERSION}/bin/apache-tomcat-${TOMCAT_VERSION}.tar.gz
    sudo useradd -r -m -U -d /opt/tomcat -s /bin/false tomcat
    sudo mkdir -p /opt/tomcat
    sudo tar -xzf apache-tomcat-${TOMCAT_VERSION}.tar.gz -C /opt/tomcat --strip-components=1
    sudo chown -R tomcat:tomcat /opt/tomcat
    
    sudo rm -rf /opt/tomcat/webapps/ROOT /opt/tomcat/webapps/ROOT.war
    sudo aws s3 cp s3://aplicacion-obligatorio-334480/aplicacion-s3 /opt/tomcat/webapps/ROOT.war
    sudo chown -R tomcat:tomcat /opt/tomcat/webapps
    
    sudo tee /etc/systemd/system/tomcat.service >/dev/null <<EOF
    [Unit]
    Description=Apache Tomcat
    After=network.target
    
    [Service]
    Type=forking
    User=tomcat
    Group=tomcat
    Environment=JAVA_HOME=/usr/lib/jvm/java-17-amazon-corretto
    Environment=DB_HOST={endpoint}
    Environment=DB_PORT=5432
    Environment=DB_NAME={DB_Name}
    Environment=DB_USER={DB_User}
    Environment=DB_PASSWORD={db_pass}
    Environment=CATALINA_PID=/opt/tomcat/temp/tomcat.pid
    Environment=CATALINA_HOME=/opt/tomcat
    Environment=CATALINA_BASE=/opt/tomcat
    ExecStart=/opt/tomcat/bin/startup.sh
    ExecStop=/opt/tomcat/bin/shutdown.sh
    Restart=on-failure
    
    [Install]
    WantedBy=multi-user.target
    EOF
    
    sudo systemctl daemon-reload
    sudo systemctl enable tomcat
    sudo systemctl restart tomcat
    sudo systemctl status tomcat
    """,
)

# Espero a que levante correctamente
ec2_id = response["Instances"]["InstanceId"]
ec2.get_waiter("instance_status_ok").wait(InstanceIds=[ec2_id])
ec2.get_waiter("instance_running").wait(InstanceIds=[ec2_id])
print("La instancia está lista para usar.")
