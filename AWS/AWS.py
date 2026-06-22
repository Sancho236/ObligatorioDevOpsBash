import boto3
import os

# Instancias
rds = boto3.client("rds")
ssm = boto3.client("ssm")
ec2 = boto3.client("ec2")
s3 = boto3.client("s3")

##### RDS #####
# Contraseña
db_pass = os.environ.get("RDS_ADMIN_PASSWORD")

# Try para no crear la instancia una segunda vez sin querer
try:

# Creo instancia
    response = rds.create_db_instance(
        DBInstanceIdentifier= "obligatoriodb",
        DBName= "obligatorio",
        DBInstanceClass= "db.t3.micro",
        Engine= "mysql",
        MasterUsername= "admin",
        MasterUserPassword= db_pass
    )
    print("Instancia creada correctamente.")
except rds.exceptions.DBInstanceAlreadyExistsFault:
    print("La instancia ya existe.")

# Waiter para que el db esté funcionando antes de seguir
rds_id = response["DBInstance"][0]["DBInstanceIdentifier"]
rds.get_waiter("db_instance_available").wait(DBInstanceIdentifier=[rds_id])
print("RDS Data Base está lista")

##### SSM PARA AMI DE INSTANCIA EC2 #####

response = ssm.get_parameters(
    Names=[
        '/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64'
    ]
)

ami = response["Parameters"][0]["Value"]

##### SECURITY GROUP #####

# Creo security Group
response = ec2.create_security_group(
        GroupName= "sg_obligatorio",
        Description="Permitir trafico web desde cualquier IP"
)
sg_id = response["GroupId"]

# Autorizo trafico entrante en puerto 8080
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

##### S3 PARA APLICACIÓN #####
s3.create_bucket(Bucket="aplicacion-obligatorio-334480")
s3.upload_file("catalogo-checkout-0.0.1-SNAPSHOT.war", "aplicacion-obligatorio-334480", "aplicacion-s3")

# Waiter
s3.BucketExists(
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
    UserData="""#!/bin/bash
    yum update -y
    yum install -y httpd
    systemctl start httpd
    systemctl enable httpd
    aws s3 cp s3://aplicacion-obligatorio-334480/aplicacion-s3 .
    """,
)

# Espero a que levante correctamente
ec2_id = response["Instances"][0]["InstanceId"]
ec2.get_waiter("instance_status_ok").wait(InstanceIds=[ec2_id])
print("La instancia está lista para usar.")
