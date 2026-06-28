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

# Despliegue del Proyecto en AWS

## 1. Actualizar el sistema

```bash
sudo dnf -y update
```

---

## 2. Instalar dependencias

### Git

```bash
sudo dnf install -y git
```

Verificar la instalación:

```bash
git --version
```

### AWS CLI

Descargar e instalar AWS CLI:

```bash
curl https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip -o awscliv2.zip

unzip awscliv2.zip

sudo ./aws/install
```

Verificar la instalación:

```bash
aws --version
```

> Si durante la instalación solicita instalar dependencias, responder **`y`**.

Si la instalación no fue correcta, ejecutar:

```bash
sudo dnf install -y awscli2 awscli
```

Verificar nuevamente:

```bash
aws --version
```

---

### Python 3

Instalar Python:

```bash
sudo dnf install -y python3
```

Verificar:

```bash
python3 --version
```

### Pip

Instalar el gestor de paquetes de Python:

```bash
sudo dnf install -y python3-pip
```

Verificar:

```bash
pip3 --version
```

### Boto3

Instalar la librería de AWS para Python:

```bash
sudo pip3 install boto3
```

---

## 3. Configurar acceso a GitHub mediante SSH

Generar una clave SSH:

```bash
ssh-keygen
```

> Se pueden dejar todas las opciones por defecto presionando **Enter** tres veces.

Mostrar la clave pública:

```bash
cat /root/.ssh/<id_creada>.pub
```

Copiar la salida completa.

En GitHub ir a:

**Settings → SSH and GPG keys → New SSH key**

- Agregar un título.
- Pegar la clave pública en **Key**.

Luego, desde el repositorio **ObligatorioDevOpsBash**, copiar la URL SSH:

**Code → Local → SSH**

Clonar el repositorio:

```bash
git clone <URL_SSH_DEL_REPOSITORIO>
```

Aceptar la huella del host cuando lo solicite:

```text
yes
```

---

## 4. Verificar archivos necesarios

Comprobar que el archivo `.war` esté en el directorio actual:

```bash
cd ObligatorioDevOpsBash/

ls
```

Verificar que exista el archivo con la contraseña de la base de datos y el script:

```bash
ls AWS/
```

Si se desea modificar la contraseña:

```bash
vi AWS/DB_pass.txt
```

---

## 5. Configurar credenciales de AWS

Ingresar a **AWS Academy**.

Ir a:

**AWS Academy Learner Lab → Modules → Launch AWS Academy Learner Lab**

Seleccionar **Start Lab**.

Una vez iniciado:

**AWS Details → AWS CLI → Show**

Copiar los siguientes datos:

- Access Key ID
- Secret Access Key
- Session Token

Configurar AWS CLI:

```bash
aws configure
```

Completar:

| Campo | Valor |
|--------|-------|
| AWS Access Key ID | (copiar desde AWS Academy) |
| AWS Secret Access Key | (copiar desde AWS Academy) |
| AWS Session Token | (copiar desde AWS Academy) |
| Default region name | `us-east-1` |
| Default output format | `json` |

Verificar que las credenciales sean correctas:

```bash
aws sts get-caller-identity
```

---

## 6. Ejecutar el script

Ingresar al directorio del proyecto:

```bash
cd AWS/
```

Ejecutar el script:

```bash
python3 AWS.py
```

Esperar a que finalice la ejecución.

---

## 7. Acceder a la aplicación

Desde la consola de AWS ingresar a **EC2 → Instances**.

Obtener la **Public IPv4 Address** de la instancia creada.

Abrir en el navegador:

```text
http://<IP_PUBLICA>:8080
```

La aplicación debería estar disponible.
