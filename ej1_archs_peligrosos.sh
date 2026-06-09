#!/bin/bash

#Còdigos de exit
#	1 - maximo parametros excedidos
#	2 - El directorio no es el ultimo parametro. Sitaxsis equivocada.
#	3 - parametros invalido
#	4 - orden de parametros incorrectos
#	5 - no hay archivos en el directorio

#Comprobaciòn de # de paràmetros, si son mas de 3, hay error
if test $# -gt 3
then
	echo "Los paràmetros son màs de los permitidos. Màximo 3." >&2
	exit 1
fi

#Determinar si los parametros son vàlidos dentro de una funcion para no afectar los parametros como tal
function param_validos() {
	while [ "$#" -gt 0 ]; do
		if test -d "$1" || test "$1" = "-d" || test "$1" = "-g"
		then
			shift
		else
			echo "Parametros invalidos" >&2
			exit 3
		fi
	done
}

param_validos "$@"

#Chequeo si alguno de los paràmetros es el directorio, en caso de serlo, lo asigno a la variable "dir". Si el directorio se encuentra en un orden equivocado, hay error y, si no hay un directorio como parametro, le asigno el directorio actual a la variable "dir". Defino cant_param con la cantidad de paramtros que hay.
case $# in
	3)
		if test -d "$3"; then
			dir="$3"
			cant_param=3
		else
			echo "El directorio no es el ùltimo parametro. Sitaxsis equivocada." >&2
			exit 2
		fi
		;;
	2)
		if test -d "$2"; then
			dir="$2"
			cant_param=2
		elif test -d "$1"; then
			echo "El directorio no es el ultimo parametro. Sitaxsis equivocada." >&2
			exit 2
		else
			dir=.
			cant_param=2
		fi
		;;
	1)
		if test -d "$1"; then
			dir="$1"
		else
			dir=.
		fi
		cant_param=1
		;;
	*)
		dir=.
		cant_param=0
		;;
esac

# Chequeo si el directorio esta vacío
arch_find=$(find "$dir" -type f)
if test -z "$arch_find"; then
	echo "No hay archivos en el directorio" >&2
	exit 5
fi


#Funcion para saber si estan las variables "-d" y "-g" o no (devuelve 1 si si o 2 si no). Debo llamar la funcion primero con "$@" y luego con mi parametro "-d" o "-g" para que este sea siempre el ùltimo parametro
function asign_param() {
	if test "$cant_param" -eq 3; then
		param=1
	elif test "$cant_param" -eq 2; then
		if test "$1" = "$3" || test "$2" = "$3"
		then
			param=1
		else
			param=2
		fi
	elif test "$cant_param" -eq 1; then
		if test "$1" = "$2"; then
			param=1
		else
			param=2
		fi
	else
		param=2
	fi
	return $param
}

asign_param "$@" -d
param_d="$?"
asign_param "$@" -g
param_g="$?"

# Funcion global ("-g") (poco eficiente)
function global() {

	wc_campo1=$(ls -l $(find "$dir" -type f) | egrep "^...x....w" | wc -l)
	wc_campo2=$(find "$dir" -type f -size +1G | wc -l)
	wc_campo3=$(find "$dir" -type f | egrep "[^/a-zA-Z0-9._]" | wc -l)
	wc_campo4=0

# Uso IFS para que el for separe por linea y no por espacio
	IFS="
	"
	for i in $(ls -l $(find "$dir" -type f)); do
		if test "$(echo "$i" | tr -s " " | cut -d" " -f2)" -gt 1; then
			wc_campo4=$((wc_campo4 + 1))
		fi
	done

	resultado=$(("wc_campo1" * 5 + "$wc_campo2" + "wc_campo3" * 3 + "wc_campo4" * 2))

# Calculo de cantidad de archivos peligrosos
	arch_peligr=0
	for i in $(ls -l $(find "$dir" -type f)); do
		if echo "$i" | egrep -q "^...x....w" || echo "$i" | egrep -q "[^/a-zA-Z0-9._]" || test "$(echo "$i" | tr -s " " | cut -d" " -f2)" -gt 1
		then
			arch_peligr=$(("$arch_peligr" + 1))
		fi
	done

# Despliegue de información
	echo
	echo "Se encontraron $arch_peligr archivos posiblemente peligrosos"
	echo
	echo "Ìndice de peligrosidad: $resultado"
}

# Para que se vea lindo
echo

# IFS con enter para que la shell parta por lineas y no por espacios
IFS="
"

# Hago las variables de lo que busco para saber si los find quedan vacìos antes de hacer el ls -l para no listar el directorio actual
arch_grandes=$(find "$dir" -type f -size +1G)
perm_sosp=$(find "$dir" -type f) | egrep "^...x....w"
arch_sosp=$(find "$dir" -type f | egrep "[^/a-zA-Z0-9._]")

# Funcion para desplegar resultados con ls -l
function despl_con_ls() {
	if test -n "$1"; then
		ls -l "$1"
	fi
}

#Funcion para desplegar resultados sin ls -l
function despl_sin_ls() {
	if test -n "$1"; then
		"$1"
	fi
}

# Despliego todos los resultados con ls -l en caso de que el param_d sea 1
if test "$param_d" -eq 1; then

	despl_con_ls "$arch_grandes"
	despl_con_ls "$perm_sosp"
	despl_con_ls "$arch_sosp"

	for i in $(ls -l $(find "$dir" -type f)); do
		if test "$(echo "$i" | tr -s " " | cut -d" " -f2)" -gt 1; then
			echo "$i"
		fi
	done

# Despliego todos los resultados sin ls -l
else

# Despliego los archivos con size +1G sin ls -l

	despl_sin_ls "$arch_grandes"

# Despliego los permisos sin ls -l una sola vez si cumple con alguna de las condiciones (por permisos, nombres o hardlinks)
	for i in $(ls -l $(find "$dir" -type f)); do
		if echo "$i" | egrep -q "^...x....w" || echo "$i" | egrep -q "[^/a-zA-Z0-9._]" || test "$(echo "$i" | tr -s " " | cut -d" " -f2)" -gt 1
		then
			echo "$i" | tr -s " " | cut -d" " -f9
		fi	
        done

fi

if test "$param_g" -eq 1; then
	global
fi

# Para que se vea lindo
echo
