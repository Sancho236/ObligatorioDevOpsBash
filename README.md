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


