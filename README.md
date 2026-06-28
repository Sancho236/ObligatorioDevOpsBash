# ObligatorioDevOpsBash
Obligatorio DevOps Junio 2026

## BASH
- Use chatgpt para saber como unir espacios para que el comando cut tome bien los campos del ls -l (tr -s " ") para el campo 4 del paràmetro global.

Prompt: "Por què no me està desplegando los campos en orden correcto?:
ls -l $(find "$dir" -type f) | cut -d" " -f2"

- Use chatgpt para que me ayudara a troubleshootear un problema que tenìa que se desplegaba "ls -l" del directorio actual si el find no encontraba archivos (Me recomendò poner un condicional antes de usar el comando con un "test -n 'archivos find con ls -l'" y recièn dentro del if hacer el "ls -l".

Promt: "Me està desplegando el directorio actual si el find no encuentra archivos"

- Use chatgpt para preguntarle còmo hacer un interlineado (separaciòn por lìneas) de una variable a concatenar con previos strings ($'\n').

Prompt: "Còmo hago para separar por lìneas una variable que concateno con otras?"

## AWS

- Asegurarme de que el sistema este actualizado

sudo dnf -y update

- Tener dependencias necesarias (git, aws cli, python y pip (gestor de paquetes python))

sudo dnf install -y git
Verificamos: git --version

curl https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip -o awscliv2.zip
unzip awscliv2.zip
sudo ./aws/install
Verificamos: aws --version (presionamos "y" si pide instalar dependencias)
- Si aùn no consiguiò instalar adecuadamente las dependencias procedemos con:

sudo dnf install -y awscli2 awscli
Verificamos: aws --version

sudo dnf install -y pyhton3
Verificamos: python3 --version

sudo dnf install -y python3-pip
Verificamos: pip3 --version

- Instalo boto3
sudo pip3 install boto3

Creo key ssh para vinvular a mi github

- ssh-keygen (podemos dejar las opciones que nos pide en default presionando enter 3 veces)
- cat /root/.ssh/<id_creada>.pub

Copiamos la salida completa y en github vamos a Settings -> SSH and GPG keys -> New SSH key -> Agregamos titulo y en "Key" pegamos la salida del cat.

Luego en el repositorio "ObligatorioDevOpsBash" -> Code -> Local -> SSH Copiamos la salida.

Volvemos a la maquina y clonamos el repo:

- git clone <la salida recien copiada>
- yes

Me aseguro que este el archivo  "*.war" en el directorio corriente
- ls

Luego me aseguro de que estè el archivo con la contraseña de la Database en el directorio AWS
- ls AWS

Si deseo cambiar la contraseña, modifico dicho archivo
- vi AWS/DB_pass.txt

Aquì logueamos en nuestra cuenta de AWS Academy. Vamos a AWS Academy Learner Lab [163859] -> Modules -> Launch AWS Academy Learner Lab y le damos a Start Lab.

Una vez iniciado nos dirigimos a AWS Details -> AWS CLI: Show
Nos va a mostrar una key ,secret access y un token


En la maquina escribimos:
- aws configure

En las siguientes opciones copiamos exactamente la key, el secret access y el token. En las siguientes opciones ponemos "us-east-1" y en la ùltima "json".

Verificamos que todas las credenciales aparezcan bien:
- aws sts get-caller-identity

Luego entramos al directorio de AWS:

- cd ObligatorioDevOpsBash
- cd AWS

Ejecutamos el script python:

- python3 AWS.py

Esperamos a que termine de ejecutar

Luego, en la consola AWS, en instancias EC2 podemos fijarnos la IP de nuestra pagina:

http://<IP_Publica>:8080

Pronto para usar.


