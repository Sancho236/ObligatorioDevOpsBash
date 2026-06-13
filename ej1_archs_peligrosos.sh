#!/bin/bash

#Còdigos de exit
#	1 - maximo parametros excedidos
#	2 - El directorio no es el ultimo parametro o hay más de uno. Sitaxsis equivocada.
#	3 - parametros invalidos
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

#Chequeo si alguno de los paràmetros es el directorio, en caso de serlo, lo asigno a la variable "dir". Si el directorio se encuentra en un orden equivocado, hay error y, si no hay un directorio como parametro, le asigno el directorio actual a la variable "dir". Defino cant_param con la cantidad de paramtros que hay. También testeo si hay mas de un parametro directorio.
case $# in
	3)
		if test -d "$3" && ! test -d "$2" && ! test  -d "$1"
		then
			dir="$3"
			cant_param=3
		else
			echo "El directorio no es el ùltimo parametro o hay más de uno. Sitaxsis equivocada." >&2
			exit 2
		fi
		;;
	2)
		if test -d "$2" && ! test -d "$1"
		then
			dir="$2"
			cant_param=2
		elif test -d "$1"; then
			echo "El directorio no es el ultimo parametro o hay más de uno. Sitaxsis equivocada." >&2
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

# Funcion para saber si estan las variables "-d" y "-g" o no (devuelve 1 si si o 2 si no). Debo llamar la funcion primero con "$@" y luego con mi parametro "-d" o "-g" para que este sea siempre el ùltimo parametro. Si se repiten parámetros, salgo.
function asign_param() {

# (3 parámetros) Si el directorio no es el tercer parámetro no llega hasta acá
	if test "$cant_param" -eq 3; then
		if test "$1" = "$2"; then
			echo "Parámetros inválidos"
			exit 3
		else
			param=1
		fi
	elif test "$cant_param" -eq 2; then
		if test "$1" = "$2"; then
			echo "Parámetros inválidos"
			exit 3
		else
			if test "$1" = "$3" || test "$2" = "$3"
			then
				param=1
			else
				param=2
			fi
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
	return "$param"
}

asign_param "$@" "-d"
param_d="$?"
asign_param "$@" "-g"
param_g="$?"

# Chequeo si el directorio esta vacío
arch_find=$(find "$dir" -type f)
if test -z "$arch_find"; then
        echo "No hay archivos en el directorio" >&2
        exit 5
fi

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

	concat=$(ls -l $(find "$dir" -type f) | egrep "^...x....w" | tr -s " " | cut -d" " -f9)
	concat+=$'\n'
	concat+=$(find "$dir" -type f -size +1G)
	concat+=$'\n'
	concat+=$(find "$dir" -type f | egrep "[^/a-zA-Z0-9._]")
	concat+=$'\n'

# Uso IFS para que el for separe por linea y no por espacio
	IFS="
	"
	for i in $(ls -l $(find "$dir" -type f)); do
		if test "$(echo "$i" | tr -s " " | cut -d" " -f2)" -gt 1; then
			concat+=$(echo "$i" | tr -s " " | cut -d" " -f9)
			concat+=$'\n'
		fi
	done

# Le resto 1 ya que toma el enter vacìo como una lìnea màs

	arch_peligr=$(( $(echo "$concat" | sort | uniq | wc -l) - 1))

# Despliegue de información
	echo
	echo "-> Se encontraron $arch_peligr archivos posiblemente peligrosos <-"
	echo
	echo "-> Ìndice de peligrosidad: $resultado <-"
}

# Despliego todos los resultados con ls -l en caso de que el param_d sea 1
if test "$param_d" -eq 1; then

# Chequeo antes de desplegar cualquier cosa si la linea me trae algùn archivo, ya que si no lo hace, el comando quedarìa "ls -l" solamente y me desplegarìa el directorio actual

	concat=""
	concat_check=$(ls -l $(find "$dir" -type f) | egrep "^...x....w" | tr -s " " | cut -d" " -f9)
	if test -n "$concat_check"; then
		concat+=$(ls -l "$concat_check")
	fi
	concat+=$'\n'

	concat_check=$(find "$dir" -type f -size +1G)
	if test -n "$concat_check"; then
		concat+=$(ls -l "$concat_check")
	fi
	concat+=$'\n'

	concat_check=$(find "$dir" -type f | egrep "[^/a-zA-Z0-9._]")
	if test -n "$concat_check"; then
		concat+=$(ls -l "$concat_check")
	fi
	concat+=$'\n'

# Uso IFS para que el for separe por linea y no por espacio
	IFS="
	"
	for i in $(ls -l $(find "$dir" -type f)); do
		if test "$(echo "$i" | tr -s " " | cut -d" " -f2)" -gt 1; then
			concat+=$(ls -l $(echo "$i" | tr -s " " | cut -d" " -f9))
			concat+=$'\n'
		fi
	done

	echo "$concat" | sort | uniq

# Despliego todos los resultados sin ls -l
else

# Despliego los permisos sin ls -l una sola vez si cumple con alguna de las condiciones (por permisos, tamaño, nombres o hardlinks)

	concat=$(ls -l $(find "$dir" -type f) | egrep "^...x....w" | tr -s " " | cut -d" " -f9)
	concat+=$'\n'
	concat+=$(find "$dir" -type f -size +1G)
	concat+=$'\n'
	concat+=$(find "$dir" -type f | egrep "[^/a-zA-Z0-9._]")
	concat+=$'\n'

# Uso IFS para que el for separe por linea y no por espacio
	IFS="
	"
	for i in $(ls -l $(find "$dir" -type f)); do
		if test "$(echo "$i" | tr -s " " | cut -d" " -f2)" -gt 1; then
			concat+=$(echo "$i" | tr -s " " | cut -d" " -f9)
			concat+=$'\n'
		fi
	done

	echo "$concat" | sort | uniq
fi

if test "$param_g" -eq 1; then
	global
fi

# Para que se vea lindo
echo

################PRUEBA##################
#echo "########PRUEBA#########"

#concat=""
#concat_check=$(ls -l $(find "$dir" -type f) | egrep "^...x....w" | tr -s " " | cut -d" " -f9)
#if test -n "$concat_check"; then
#	concat+=$(ls -l "$concat_check")
#fi
#concat+=$'\n'

#concat_check=$(find "$dir" -type f -size +1G)
#if test -n "$concat_check"; then
#	concat+=$(ls -l "$concat_check")
#fi
#concat+=$'\n'

#concat_check=$(find "$dir" -type f | egrep "[^/a-zA-Z0-9._]")
#if test -n "$concat_check"; then
#	concat+=$(ls -l "$concat_check")
#fi
#concat+=$'\n'

# Uso IFS para que el for separe por linea y no por espacio
#IFS="
#"
#for i in $(ls -l $(find "$dir" -type f)); do
#	if test "$(echo "$i" | tr -s " " | cut -d" " -f2)" -gt 1; then
#		concat+=$(ls -l $(echo "$i" | tr -s " " | cut -d" " -f9))
#		concat+=$'\n'
#	fi
#done

#echo "$concat" | sort | uniq

