# ObligatorioDevOpsBash
Obligatorio DevOps Junio 2026

# BASH

## Funcionamiento

El script se enfoca en encontrar archivos que pueden ser considerados peligrosos teniendo en cuenta los siguientes criterios:

1) Tiene permisos de ejecuciòn para root y escritura para "otros" (others). (Peligrosidad 5)
2) Su tamaño es mayor a 1GB. (Peligrosidad 1)
3) Su nombre contiene caracteres no alfanumèricos (excepto . y _ ). (Peligrosidad 3)
4) Es un archivo regular y tiene màs de un hardlink. (Peligrosidad 2)

El script busca archivos con dichas caracterìsticas, hace un càluclo de la peligrosidad total y los muestra en pantalla segùn los parametros utilizados.

## Paràmetros permitidos

Los paràmetros a utilizar son:

"-g") Informe global de peligrosidad (Cantidad de archivos sospechosos e ìndice de peligrosidad)

"-d") Informaciòn detallada de los archivos encontrados (Permisos, hardlinks, dueño, grupo, ùltima fecha de modificaciòn y el nombre del archivo)

## Sintaxsis

La sintaxsis del script es la siguiente:

```bash
<Ruta donde se encuentre el script>./ej1_archs_peligrosos.sh <Paràmetros flags> <Paràmetro directorio>
```

Ejemplo:

```bash 
/root/ObligatorioDevOpsBash/BASH/./ej1_archs_peligrosos.sh -d -g /root/Prueba_ej_bash/sospechoso/
```

---

## Aclaraciones

1) Los paràmetros deben estar separados por espacios y deben colocarse si o si antes del directorio (si el directorio no es el ùltimo paràmetro o se especifica màs de uno, el script dejarà de ejecutarse con su respectivo mensaje de error).
2) Si no especifico el directorio, el script se ejecutarà en el directorio actual.
3) Si no se le pasan paràmetros, mostrarà ùnicamente el nombre de los archivos con su respectiva ruta relativa.
4) Si escribo un paràmetro no especificado o màs de los paràmetros permitidos (tres) dejarà de ejecutarse el script con su respectivo mensaje de error.
5) No puedo repetir paràmetros. En caso de hacerlo, dejarà de ejecutar el script con su respectivo mensaje de error.
6) Los paràmetros "flags" pueden ir en cualquier òrden y no es necesario usar todos los paràmetros para ejecutar el script.
7) Si el directorio se encuentra vacìo, dejarà de ejecutar el script con su respectivo mensaje de error.

---
---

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
