import boto3
import os

# Instancias
rds.client = boto3.client("rds")
ssm = boto3.client("ssm")
ec2 = boto3.client('ec2')


##### RDS #####
# Contraseña
db_pass = os.environ.get("RDS_ADMIN_PASSWORD")

# Try para no crear la instancia una segunda vez sin querer
try:

# Creo instancia
    response = client.create_db_instance(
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

################

##### SSM PARA AMI DE INSTANCIA EC2 #####

response = ssm.get_parameters(
    Names=[
        '/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64'
    ]
)

ami = response["Parameters"][0]["Value"]

###############

##### EC2 #####
response = ec2.run_instances(
    ImageId=ami,
    MinCount=1,
    MaxCount=1,
    InstanceType="t2.micro"
)
instance_id = response["Instances"][0]["InstanceId"]
print("Instancia EC2 creada.")

###############
