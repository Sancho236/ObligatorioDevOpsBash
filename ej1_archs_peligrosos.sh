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
	while [ $# -gt 0 ]; do
		if test -d "$1" || "$1" = "-d" || "$1" = "-g"; then
			shift
		else
			echo "Parametros invalidos" >&2
			exit 3
		fi
	done
}

param_validos $@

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
			cant_param=1
		else
			dir=.
		fi
		;;
	*)
		dir=.
		cant_param=0
		;;
esac

#Asigno la variable detalle ("-d" o no)
if test cant_param -eq 3; then
	detalle="ls -l"
elif cant_param -eq 2; then
	if test "$1" = "-d" || "$2" = "-d"; then
		detalle="ls -l"
	else
		detalle=""
	fi
elif cant_param -eq 1; then
	if test "$1" = "-d"; then
		detalle="ls -l"
	else
		detalle=""
	fi
else
	detalle=""
fi

#Funcion global (poco eficiente)
function global() {
	arch_find=$(find "$dir" -type f)
	if test -z "$arch_find"; then
		echo "No hay archivos en el directorio" >&2
		exit 5
	fi
	campo1=$((5 * $(ls -l $arch_find | egrep "^...x....w" | wc -l)))
	campo2=$(find "$dir" -type f -size +1G | wc -l)
	campo3=$((3 * $(find "$dir" -type f | egrep "[^/a-zA-Z0-9._]" | wc -l)))
	campo4=0
# Uso IFS para que el for separe por linea y no por espacio
	IFS="
	"
	for i in $(ls -l $arch_find); do
		if test "$(echo "$i" | tr -s " " | cut -d" " -f2)" -gt 1; then
			campo4=$((campo4 + 2))
		fi
	done

	resultado=$((campo1 + campo2 + campo3 + campo4))
	echo "$resultado"
}


