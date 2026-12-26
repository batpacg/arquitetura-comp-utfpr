#!/usr/bin/env bash


case "$1" in
	help | h | -h | --help)
		echo "$0 [folder] [name]"
		;;
	*)
		folder="$1"
		name="$2"
		zip -j -r Eq03-"$name".zip "$folder"
		;;
esac
